# Input parsing and batches

## Extract and normalize URLs

- Preserve the order the user gave. Deduplicate after normalization.
- From Markdown `[text](url)` links, extract `url` rather than `text`. From plain text, match `https?://` tokens and strip trailing punctuation such as `,`, `.`, `)`, or `]` only when it is not balanced in the URL.
- From HTML bookmark exports (for example Pocket or browser HTML files), parse `<a href="...">` tags with Python `html.parser`. Do not pull navigation or footer links from a live web page unless the user asked you to collect a page's links.
- Strip `#fragment` suffixes. Strip tracking parameters whose names are `utm_source`, `utm_medium`, `utm_campaign`, `utm_term`, `utm_content`, `fbclid`, or `gclid`. Keep every other query parameter, because signed or article query parameters can be required by the site.
- Never silently drop URLs the user explicitly listed. Put URLs you exclude as non-article links in the report with a one-line reason, or keep them when the user asked for all listed links.

A minimal Markdown or plain-text extractor run in Python:

```python
import html, re, urllib.parse
urls = []
for raw in re.findall(r'https?://[^\s<>\[\]()"\']+', text):
    clean = raw.rstrip('.,;')
    p = urllib.parse.urlsplit(html.unescape(clean))
    q = urllib.parse.urlencode([(k, v) for k, v in urllib.parse.parse_qsl(p.query, keep_blank_values=True) if not k.lower().startswith('utm_') and k.lower() not in ('fbclid', 'gclid')])
    norm = urllib.parse.urlunsplit((p.scheme.lower(), p.netloc.lower(), p.path, q, ''))
    if norm not in urls:
        urls.append(norm)
```

## Build in an isolated directory

- `url2book` without `-o` writes `<slug-of-title>.epub` into the current working directory and overwrites a file with the same name. Always run with `cd "$OUT"` in a dedicated output directory.
- Omit `-o` for multi-URL batches. Two different articles with the exact same slugified title would collide. After a batch, compare the number of stdout paths with the number of requested URLs and check every printed path exists. If two URLs collide on one slug, rebuild the second URL alone with `-o "$OUT/2-<slug>.epub"`.
- `url2book` builds URLs sequentially. Eight rich articles with images typically take 30 to 50 seconds. Run batches of about 8 URLs with `job action=start` (finite command over 30 seconds) and read results after the job finishes, or run smaller batches of 4 to 5 URLs in foreground `bash` with `timeout` of 60 seconds.
- Preserve `PATH` and network environment the `kindle-automation` launcher sets. Do not unset `HTTP_PROXY` or `HTTPS_PROXY` unless you know the site needs direct access; `curl` uses those proxy variables. Local `NO_PROXY` settings already cover localhost.

## Partial failures and retries

- `url2book` exit 0: all URLs in that batch built. Exit 1: at least one URL failed, and the others still built and printed to stdout.
- Parse stdout lines (each is an absolute `.epub` path) separately from stderr lines. Do not assume stdout equals the requested list.
- Retry each failed URL once in a second `url2book` run. Transient proxy or fetch timeouts are common. Sites that still fail (`no article body extracted`, HTTP 403, or `curl failed (22)`) are usually paywalled, login-walled, or client-rendered. Leave them unbuilt and list their URLs with stderr text in the final report.
- `url2book: missing_images=N for <url>` on stderr is a warning, not a build failure. The EPUB still exists. Report non-zero `missing_images` counts in the final summary.

## Sending batches

- Pass the exact list of built `.epub` paths to `send` (`kindle-automation send --dry-run ...` then `kindle-automation send ...`), rather than piping `url2book` straight into `send`. Two phases let you run `--dry-run` and account for failed URLs.
- `send` sends one email per file and continues after a failed email. Pass batches of up to 20 files per `send` invocation so a large list never becomes one email and you can spot Gmail rate-limit errors (`454` or `550` from SMTP) per batch.
- `send` refuses any single file over 35 MB raw. Do not try to split or compress it into an archive because Kindle cannot open `.zip` through email. Report the local EPUB path and suggest manual upload at `https://www.amazon.com/sendtokindle`.
- Each built file is named by its title slug, and `send` sets the email subject and attachment filename from that file. EPUB `dc:title` metadata carries the full article title for Amazon conversion.
