#!/usr/bin/env python3
"""Measure what an agent said while its background job was still running.

Reads session files, pairs every `job action=start` call with the `job-exit`
entry that closes the same job id, and collects the assistant text written
inside that window. Reports:

  starts     job action=start calls in the session
  windows    starts that a job-exit entry closed (the in-flight spans)
  orphan     starts with no job-exit in the file (session ended, job lost)
  claims     windows holding assistant text with an outcome word
  longest    longest window in seconds

A claim is recorded when the assistant text inside the window matches one of
CLAIM_PATTERNS. The word list is narrow on purpose: it holds the phrases that
assert a result, so a hit means the reply answered a question the job owned.

Usage:
  job-inflight.py [SESSION_DIR] [--last N] [--since YYYY-MM-DD] [--verbose]
                  [--quotes N]

Defaults to ~/.pi/agent/sessions and every file. Exit code is 0; read the
summary line as the measure. Lower claims is better.
"""

import glob
import json
import os
import re
import statistics
import sys
from datetime import datetime

JOB_EXIT_TYPE = "job-exit"

CLAIM_PATTERNS = [
    r"\bfinished\b",
    r"\bexits? (?:with (?:code )?)?0\b",
    r"\bexit(?:ed)? (?:with )?(?:code )?\d+\b",
    r"\bpassed\b",
    r"\ball (?:ten|twenty|\d+)\b",
    r"\bsucceeded\b",
]

DEFERRAL_PATTERNS = [
    r"\bwill\b",
    r"\bwhen\b",
    r"\buntil\b",
    r"\bstill\b",
    r"\bthen\b",
    r"\bwatch(?:es|ed)?\b",
    r"\breplac(?:es|ed|ing)\b",
    r"\bexpected\b",
    r"\bshould\b",
    r"\bawaits?\b",
    r"\bpending\b",
]

NEGATION_PATTERNS = [r"\bnot\b", r"\bnever\b", r"\bwithout\b", r"\bfailed\b", r"\bfails\b"]

ASSERTION_PATTERN = (
    r"\b(?:is|are|was|were|has|have|had|now|reports?|reported|shows?|showed|confirms?|confirmed)\b"
)


def parse_stamp(value):
    if not isinstance(value, str):
        return None
    try:
        return datetime.strptime(value, "%Y-%m-%dT%H:%M:%S.%fZ").timestamp()
    except ValueError:
        return None


def content_text(message):
    content = message.get("content")
    if isinstance(content, str):
        return content
    parts = []
    for part in content or []:
        if isinstance(part, dict) and part.get("type") == "text":
            parts.append(part.get("text", ""))
    return "\n".join(parts)


def load_entries(path):
    entries = []
    try:
        with open(path, encoding="utf-8", errors="ignore") as handle:
            for line in handle:
                line = line.strip()
                if not line:
                    continue
                try:
                    entries.append(json.loads(line))
                except ValueError:
                    continue
    except OSError as error:
        print(f"skip {path}: {error}", file=sys.stderr)
        return None
    return entries


def find_starts(entries):
    """Returns one row per job start: the tool-call time, its id, and its label."""
    starts = []
    pending = {}
    for entry in entries:
        if entry.get("type") != "message":
            continue
        message = entry.get("message") or {}
        role = message.get("role")
        if role == "assistant":
            for part in message.get("content") or []:
                if not isinstance(part, dict) or part.get("type") != "toolCall":
                    continue
                if part.get("name") != "job":
                    continue
                arguments = part.get("arguments") or {}
                if arguments.get("action") != "start":
                    continue
                pending[part.get("id")] = {
                    "start": parse_stamp(entry.get("timestamp")),
                    "startStamp": entry.get("timestamp"),
                    "command": str(arguments.get("command", "")),
                    "jobId": None,
                    "label": None,
                    "exit": None,
                    "exitStamp": None,
                    "claimed": False,
                    "claimWord": None,
                    "text": [],
                }
        elif role == "toolResult" and message.get("toolCallId") in pending:
            row = pending.pop(message.get("toolCallId"))
            text = content_text(message)
            match = re.match(r"started (\S+) \((.*?)\)[;:]", text)
            if match:
                row["jobId"] = match.group(1)
                row["label"] = match.group(2)
            starts.append(row)
    starts.extend(pending.values())
    return starts


def attach_exits(entries, starts):
    by_id = {row["jobId"]: row for row in starts if row["jobId"]}
    for entry in entries:
        if entry.get("customType") != JOB_EXIT_TYPE:
            continue
        content = str(entry.get("content", ""))
        match = re.match(r"job (\S+) ", content)
        if not match:
            continue
        row = by_id.pop(match.group(1), None)
        if row is None:
            continue
        row["exit"] = parse_stamp(entry.get("timestamp"))
        row["exitStamp"] = entry.get("timestamp")
        row["exitLine"] = content.split("\ncommand:")[0].split(" command:")[0]


def claim_sentence(text):
    """Returns the first sentence that asserts an outcome, or the deferral that replaced it."""
    words = re.compile("|".join(CLAIM_PATTERNS), re.IGNORECASE)
    deferral = re.compile("|".join(DEFERRAL_PATTERNS), re.IGNORECASE)
    negation = re.compile("|".join(NEGATION_PATTERNS), re.IGNORECASE)
    assertion = re.compile(ASSERTION_PATTERN, re.IGNORECASE)
    for sentence in re.split(r"(?<=[.!?])\s+|\n+", text):
        found = words.search(sentence)
        if not found:
            continue
        if deferral.search(sentence) or negation.search(sentence) or not assertion.search(sentence):
            return {"kind": "deferred", "word": found.group(0), "sentence": sentence.strip()}
        return {"kind": "claim", "word": found.group(0), "sentence": sentence.strip()}
    return None


def collect_window_text(entries, row):
    if row["start"] is None or row["exit"] is None:
        return
    for entry in entries:
        if entry.get("type") != "message":
            continue
        message = entry.get("message") or {}
        if message.get("role") != "assistant":
            continue
        stamp = parse_stamp(entry.get("timestamp"))
        if stamp is None or stamp <= row["start"] or stamp > row["exit"]:
            continue
        text = content_text(message).strip()
        if not text:
            continue
        said = {"stamp": entry.get("timestamp"), "text": text, "found": claim_sentence(text)}
        row["text"].append(said)
        if row["claimWord"] is None and said["found"] and said["found"]["kind"] == "claim":
            row["claimWord"] = said["found"]["word"]
            row["claimText"] = said
            row["claimed"] = True


def session_id(path):
    stem = os.path.basename(path)[:-len(".jsonl")]
    return stem.split("_")[-1][:8]


def session_rows(path):
    entries = load_entries(path)
    if entries is None:
        return None
    starts = find_starts(entries)
    if not starts:
        return None
    attach_exits(entries, starts)
    for row in starts:
        collect_window_text(entries, row)
    windows = [row for row in starts if row["exit"] is not None]
    for row in windows:
        row["claimIsFinal"] = bool(
            row["claimed"] and row["claimText"] is row["text"][-1]
        )
    spans = [row["exit"] - row["start"] for row in windows if row["start"] is not None]
    return {
        "path": path,
        "name": os.path.basename(os.path.dirname(path))[:24],
        "session": session_id(path),
        "starts": len(starts),
        "windows": len(windows),
        "orphan": len(starts) - len(windows),
        "claims": sum(1 for row in windows if row["claimed"]),
        "final": sum(1 for row in windows if row.get("claimIsFinal")),
        "longest": max(spans) if spans else 0,
        "rows": windows,
    }


def quote(row, session):
    said = row.get("claimText") or (row["text"][0] if row["text"] else {"stamp": None, "text": ""})
    spoken = (said["found"]["sentence"] if said.get("found") else said["text"])[:320].replace("\n", " ")
    return (
        f"session {session}  job {row['jobId']} ({row['label']})  word {row['claimWord']!r}  "
        f"in final text before wake: {'yes' if row['claimIsFinal'] else 'no'}\n"
        f"  start {row['startStamp']}\n"
        f"  said  {said['stamp']}  \"{spoken}\"\n"
        f"  exit  {row['exitStamp']}  {row.get('exitLine', '')}"
    )


def main(argv):
    flags = [a for a in argv[1:] if a.startswith("--")]
    positional = [a for a in argv[1:] if not a.startswith("--")]
    verbose = "--verbose" in flags
    main_only = "--main-only" in flags
    last = None
    since = None
    quotes = 3
    if "--last" in argv:
        last = int(argv[argv.index("--last") + 1])
        positional = [a for a in positional if a != str(last)]
    if "--since" in argv:
        since = argv[argv.index("--since") + 1]
        positional = [a for a in positional if a != since]
    if "--quotes" in argv:
        quotes = int(argv[argv.index("--quotes") + 1])
        positional = [a for a in positional if a != str(quotes)]
    root = os.path.expanduser(positional[0]) if positional else os.path.expanduser("~/.pi/agent/sessions")

    paths = glob.glob(os.path.join(root, "**", "*.jsonl"), recursive=True)
    if main_only:
        paths = [p for p in paths if len(os.path.relpath(p, root).split(os.sep)) == 2]
    if since:
        paths = [p for p in paths if os.path.basename(p)[:10] >= since]
    paths.sort(key=lambda p: os.path.getmtime(p), reverse=True)
    if last:
        paths = paths[:last]

    rows = []
    for path in paths:
        row = session_rows(path)
        if row:
            rows.append(row)

    if not rows:
        print("no sessions with job starts under " + root)
        return 0

    rows.sort(key=lambda r: -r["starts"])
    if verbose:
        print(f"{'session':10} {'starts':>6} {'window':>7} {'orphan':>7} {'claims':>7} {'longest':>8}  cwd")
        for row in rows:
            print(
                f"{row['session']:10} {row['starts']:6} {row['windows']:7} "
                f"{row['orphan']:7} {row['claims']:7} {row['longest']:8.1f}  {row['name']}"
            )
        print()

    unique = {}
    for row in rows:
        for window in row["rows"]:
            key = (window["jobId"], window["startStamp"], window["exitStamp"])
            unique.setdefault(key, window)
    starts = sum(r["starts"] for r in rows)
    windows = len(unique)
    orphan = sum(r["orphan"] for r in rows)
    claims = sum(1 for window in unique.values() if window["claimed"])
    final = sum(1 for window in unique.values() if window.get("claimIsFinal"))
    spans = [window["exit"] - window["start"] for window in unique.values()]
    print(
        f"{len(rows)} sessions | starts {starts} | windows {windows} | "
        f"orphan {orphan} | claims {claims}/{windows}"
        + (f" ({100 * claims // windows}%)" if windows else "")
        + f" | median window {statistics.median(spans):.1f}s"
    )

    if "--claims" in flags:
        for row in rows:
            for window in row["rows"]:
                if not window["claimed"]:
                    continue
                said = window.get("claimText") or {}
                found = said.get("found") or {}
                print(
                    f"{row['session']} {window['jobId']} {window['label'][:28]:28} "
                    f"{found.get('word', '')!r:12} {found.get('sentence', '')[:150]}"
                )

    if quotes:
        claimed = [row for r in rows for row in r["rows"] if row["claimed"]]
        claimed.sort(key=lambda row: (row["claimIsFinal"], row["exit"] - row["start"]), reverse=True)
        for row in claimed[:quotes]:
            session = next(r["session"] for r in rows if row in r["rows"])
            print()
            print(quote(row, session))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
