# Setup, preflight, and failure handling

## Facts about kindle-automation

- Package source lives at `/Users/walkerw/Research/rice-configuration/packages/kindle-automation`. If `kindle-automation` is missing from `PATH` or broken, run `bin/rice apply kindle-automation` from that repository and check `bin/rice status kindle-automation` reports `linked`.
- Installed command: `~/.local/bin/kindle-automation`. Venv: `~/.local/share/kindle-automation/venv` with `trafilatura` and `pillow`.
- Non-secret email settings file: `~/.config/kindle-automation/send.json` (mode `600`, directory mode `700`). Fields: `smtp_user`, `smtp_host` (default `smtp.gmail.com`), `smtp_port` (default `465`), `security` (`ssl`, `starttls`, or `none`), `kindle_email`. It never holds passwords.
- Password sources at send time, checked in this order: `KINDLE_SMTP_PASS` environment variable first, otherwise macOS Keychain generic password with service `kindle-automation` and account equal to `smtp_user`.
- Gmail SMTP connects directly over TCP to `smtp.gmail.com:465` with SSL (`smtplib` ignores `HTTP_PROXY`). Direct port 465 to `smtp.gmail.com` is verified reachable from this machine.

## Read-only preflight check

Run this before building a list or sending. It prints no secret characters:

```python
import json, os, stat, subprocess
from pathlib import Path
p = Path.home() / '.config/kindle-automation/send.json'
cfg = None
if not p.is_file():
    print('config=missing')
else:
    try:
        loaded = json.loads(p.read_text())
        cfg = loaded if isinstance(loaded, dict) else None
    except json.JSONDecodeError:
        cfg = None
    if cfg is None:
        print('config=invalid_json_or_not_object')
if cfg is not None:
    user = cfg.get('smtp_user')
    kindle = cfg.get('kindle_email')
    print('config_mode=', oct(stat.S_IMODE(p.stat().st_mode)), 'smtp_user=', user, 'kindle_email=', kindle)
    if not user or not kindle:
        print('config=missing_fields')
    elif os.environ.get('KINDLE_SMTP_PASS'):
        print('password_source=env KINDLE_SMTP_PASS')
    else:
        g = subprocess.run(['/usr/bin/security', 'find-generic-password', '-s', 'kindle-automation', '-a', user, '-w'], capture_output=True, text=True, timeout=15)
        val = g.stdout.rstrip('\n') if g.returncode == 0 else ''
        print('password_source=keychain' if g.returncode == 0 and val else 'password_source=missing', 'len=', len(val), 'spaces=', val.count(' '))
```

For `gmail.com` app passwords the expected shape is 16 letters with 0 spaces. Never print `val` itself.

## First-time setup

Two account steps only the user can perform on external sites:

1. Enable Google 2-Step Verification and create a 16-letter app password at `https://myaccount.google.com/apppasswords`. Regular Google passwords fail SMTP login.
2. Add the exact sending Gmail address (`smtp_user`) to Amazon's Approved Personal Document E-mail List at `https://www.amazon.com/mycd` under Preferences, Personal Document Settings.

Steps an agent can run or guide:

- Configure non-secret settings once you have both addresses (ask the user for either address you do not know; never guess a Kindle address):
  `kindle-automation send --configure --smtp-user <gmail> --kindle-email <kindle-email>`
- Store the app password in Keychain: the user runs `kindle-automation send --set-password` in an interactive terminal. Non-interactive shells such as tool `bash` have no TTY, so `--set-password` there reads one stdin line instead of prompting.
- Known pitfall: Google displays app passwords as four groups of 4 letters (`xxxx xxxx xxxx xxxx`). If a user pastes spaces into `--set-password`, Keychain holds 19 characters and Gmail returns `535`. Check only the `spaces` count from the preflight script. When `len(val)` is 19 and `spaces` is 3 and the non-space characters are 16 letters, an agent may rewrite that entry without spaces via Python `subprocess.run` passing the password only through child environment (`KA_PASS`) to `/bin/sh -c 'exec /usr/bin/security add-generic-password -U -s "$KA_SVC" -a "$KA_ACCT" -w "$KA_PASS"'`, never on command-line arguments. Verify `len == 16` and `spaces == 0` afterwards.

## Failure codes and what to do

- `535 ... Username and Password not accepted` or `SMTPAuthenticationError`: wrong password type (normal password instead of app password), stale revoked app password, or spaces in stored value. Check `spaces` count first, then ask user for a fresh app password.
- `SMTP password not found ... --set-password` and exit 1: password missing in Keychain and `KINDLE_SMTP_PASS` unset. Ask user to run `kindle-automation send --set-password` in a terminal.
- `config missing at ...` and exit 1: run `--configure` with confirmed `--smtp-user` and `--kindle-email`.
- `send` exits 0 and prints `sent ... -> <kindle_email>`: Gmail SMTP accepted each of those messages (`250` response). It does not prove Amazon accepted them or delivered to a device.
- Nothing on Kindle after a few minutes: Amazon may reject unapproved senders after SMTP receipt and email a rejection notice to the sender's Gmail. Tell user to check their Gmail inbox for Amazon notices and confirm the exact `smtp_user` string is on the Amazon Approved Personal Document E-mail List. Kindle must be online and synced.
- Do not send test emails to arbitrary addresses. Only send to the configured `kindle_email` (or a `--to` the user explicitly gave) when the user asked to send.
