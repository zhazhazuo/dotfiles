---
name: kindle-reading-list
description: Use when the user asks to turn a reading list, list of article links, bookmarks export, or saved URLs into books on their Kindle, or asks to send articles from a reading list to their Kindle by email.
disable-model-invocation: true
---

# Kindle reading list

Turn a reading list or article URLs into EPUB books with `kindle-automation url2book` and deliver
them with `kindle-automation send`. Keep build facts, SMTP facts, and Kindle delivery separate in
what you report.

## When to use

- The user hands over a reading list as pasted links, a Markdown or text file, a bookmarks export, or a message and wants it on their Kindle.
- The user asks to convert articles into EPUB files and email them to their Kindle address.

Do not use for print or layout documents that must be PDF. `url2book` produces EPUB only and never runs Chrome.

## Process

1. Extract the article URLs the user gave, deduplicate in order, and count them. For Markdown, HTML bookmark exports, or more than 8 URLs, read `references/input-and-batches.md` first.
2. Run `command -v kindle-automation` and then run the preflight script from `references/setup-and-failures.md`. It checks `send.json` presence and fields (reporting `config=missing`, `config=invalid_json_or_not_object`, or `config=missing_fields` when unusable) and whether the password comes from `KINDLE_SMTP_PASS` or Keychain, with counts only and never password text.
3. If `send.json` is missing, malformed, missing fields, or the password is missing, read `references/setup-and-failures.md`. Never invent an email address, never ask the user to paste a password in chat, and never write a password to a file. You can run `send --configure` once you have `smtp_user` and `kindle_email`. Only the user runs `kindle-automation send --set-password` in an interactive terminal.
4. Make one clean output directory outside any git checkout and resolve its physical path: `OUT=$(CDPATH= cd -- "$(mktemp -d /tmp/kindle-reading-list.XXXXXX)" && pwd -P)`. By default `url2book` writes `<slug>.epub` into the current directory, so run `cd "$OUT" && kindle-automation url2book URL...` inside it. `url2book` builds sequentially: run batches of 4–5 URLs in foreground `bash` (`timeout: 60`), or run larger batches of about 8 URLs with `job action=start` as background jobs.
5. Read exit codes, stdout, and stderr separately: exit 1 means some URLs failed while stdout still lists the resolved absolute paths of EPUBs that built (matching `$OUT`). Check each stdout file exists. Also capture stderr `url2book: missing_images=N for <url>` warnings, which arrive with exit 0. Retry failed URLs once and read `references/input-and-batches.md` before retrying. Do not send failed or unbuilt items.
6. Pass the exact resolved file paths from `url2book` stdout in step 5 to `kindle-automation send --dry-run <built-epub-files...>`. Expected result is one `would send <path> -> <recipient>` line per input file with `<recipient>` equal to `kindle_email` in `send.json` (or the `--to` the user explicitly gave). If any input file is missing from those lines or any recipient differs, stop and report the mismatch without running the real `send`.
7. Send the real batch with `kindle-automation send <built-epub-files...>` when the user asked to put the list on their Kindle. That request is the user's authorization for the default configured Kindle address. `send` reads Keychain or `KINDLE_SMTP_PASS` itself and runs without a terminal. Record every `sent` stdout line and the exit code.
8. Report facts in this order: built count, failed or skipped URLs with their error text, non-zero `missing_images` warnings per URL (or state none), resolved EPUB output directory `$OUT`, `--dry-run` recipient, `send` exit code and `sent` lines. State that SMTP success means Gmail accepted the messages for delivery, not that they already appear on Kindle.

## Progressive disclosure

- `references/input-and-batches.md`: read when parsing list files or bookmark exports, handling tracking parameters or slug collisions, or processing more than 8 URLs.
- `references/setup-and-failures.md`: read on preflight, first-time setup, missing Keychain entries, `535` login failures, `url2book` extraction errors, size refusals, or mail that never reaches Kindle.

## Constraints

- Keep EPUB builds out of project directories and git checkouts. Never commit `send.json`, EPUB outputs, or Kindle email addresses unless the user explicitly asks.
- Never run `--format pdf` with `url2book` or use Chrome to print articles to PDF. Chrome headless launches caused macOS Keychain dialogs.
- Pass `-o` to `url2book` only with a single URL.
- Run `send --dry-run` before `send` unless the user explicitly asked to skip checks.
- Do not read the user's Gmail inbox with IMAP or print Keychain values to check delivery unless the user asks.
