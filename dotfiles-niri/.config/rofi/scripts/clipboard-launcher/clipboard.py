#!/usr/bin/env python3
"""Rofi script modes. Selection identity is independent of displayed text."""
from functools import lru_cache
import hashlib
import os
from pathlib import Path
import re
import subprocess
import sys

PINS = Path.home() / '.cache/clipboard_pins'  # Preserve existing pins.
COMMAND_TIMEOUT = 5


def run(*args, data=None):
    return subprocess.run(args, input=data,
                          stdin=subprocess.DEVNULL if data is None else None,
                          stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                          timeout=COMMAND_TIMEOUT, check=True).stdout


def clean(text):
    return ''.join(c if c.isprintable() else ' ' for c in text).strip()


def header(key, value):
    print(f'\0{key}\x1f{value}')


def row(text, identity, icon, meta=''):
    print(f'{clean(text)}\0info\x1f{identity}\x1ficon\x1f{icon}\x1fmeta\x1f{clean(meta)}')


def icon_for(text):
    if re.search(r'\[\[.*binary data', text):
        return 'image-x-generic' if re.search(r'\b(png|jpg|jpeg|webp|gif)\b', text, re.I) else 'application-octet-stream'
    if re.match(r'https?://', text.strip()):
        return 'web-browser'
    return 'text-x-generic'


@lru_cache(maxsize=1)
def history():
    items = []
    for line in run('cliphist', 'list').decode('utf-8', 'replace').splitlines()[:50]:
        ident, sep, preview = line.partition('\t')
        if sep and ident.isdigit():
            items.append((ident, preview))
    return items


def copy(data):
    # Do not pipe binary clipboard data through shell variables or append newlines.
    # wl-copy forks a clipboard owner. A PIPE on stderr can stay open in that
    # child, making communicate() (and therefore Rofi) wait until ownership ends.
    subprocess.run(['wl-copy'], input=data, stdout=subprocess.DEVNULL,
                   stderr=subprocess.DEVNULL, timeout=COMMAND_TIMEOUT, check=True)


def render(mode, error=None):
    items = history() if mode == 'history' else []
    header('no-custom', 'true')
    header('use-hot-keys', 'true')
    header('keep-selection', 'true')
    header('keep-filter', 'true')
    header('message', error or ('Enter: Copy · Alt+P: Pin · Alt+D: Delete' if mode == 'history'
                               else 'Enter: Copy · Alt+D: Unpin'))
    if mode == 'history':
        header('urgent', '0')
        row('Clear all history', 'clear', 'edit-clear')
        for ident, preview in items:
            row(preview, 'history:' + ident, icon_for(preview))
    elif mode == 'pinned':
        for preview in sorted(PINS.glob('*.preview')):
            if re.fullmatch(r'[a-f0-9]{12,64}', preview.stem) and preview.with_suffix('.content').is_file():
                with preview.open(errors='replace') as stream:
                    text = stream.read(256)
                row(text, 'pin:' + preview.stem, 'bookmark-new')


def notify(message, icon):
    try:
        subprocess.Popen(['notify-send', '-a', 'Clipboard', '-t', '1500',
                          '-i', icon, 'Clipboard', message],
                         stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                         stderr=subprocess.DEVNULL, start_new_session=True)
    except OSError:
        pass


def act(mode, event, info):
    if mode == 'history' and info == 'clear' and event == '1':
        run('cliphist', 'wipe')
        history.cache_clear()
        notify('History cleared; pinned items preserved', 'edit-clear')
        return False
    if mode == 'history' and re.fullmatch(r'history:\d+', info):
        ident = info.split(':', 1)[1]
        if event == '11':
            run('cliphist', 'delete', data=ident.encode())
            history.cache_clear()
            notify('History item deleted', 'edit-delete')
        elif event in ('1', '10'):
            # cliphist accepts a bare ID, but does not strip a trailing newline.
            content = run('cliphist', 'decode', data=ident.encode())
            if event == '1':
                copy(content)
                notify('Copied to clipboard', 'edit-copy')
                return True
            preview = dict(history()).get(ident, 'Pinned item')
            key = hashlib.sha256(content).hexdigest()
            PINS.mkdir(parents=True, exist_ok=True, mode=0o700)
            (PINS / (key + '.content')).write_bytes(content)
            (PINS / (key + '.preview')).write_text(clean(preview)[:75])
            notify('Item pinned', 'bookmark-new')
    elif mode == 'pinned' and re.fullmatch(r'pin:[a-f0-9]{12,64}', info):
        key = info.split(':', 1)[1]
        if event == '1':
            copy((PINS / (key + '.content')).read_bytes())
            notify('Pinned item copied', 'edit-copy')
            return True
        if event == '11':
            for ext in ('.preview', '.content'):
                (PINS / (key + ext)).unlink(missing_ok=True)
            notify('Item unpinned', 'edit-delete')
    return False


def main():
    os.umask(0o077)
    mode = sys.argv[1]
    if mode not in ('history', 'pinned'):
        return
    try:
        if act(mode, os.environ.get('ROFI_RETV', '0'), os.environ.get('ROFI_INFO', '')):
            return
        render(mode)
    except (OSError, subprocess.CalledProcessError, subprocess.TimeoutExpired) as exc:
        # Avoid including clipboard contents or command stderr in the UI.
        if isinstance(exc, subprocess.TimeoutExpired):
            message = 'Clipboard command timed out. Press Enter to retry.'
        elif isinstance(exc, subprocess.CalledProcessError):
            command = ' '.join(exc.cmd[:2]) if exc.cmd[0] == 'cliphist' else 'wl-copy'
            message = f'{command} failed (exit {exc.returncode}). Press Enter to reload.'
        else:
            message = 'Clipboard file or command unavailable. Press Enter to retry.'
        header('no-custom', 'true')
        header('urgent', '')
        header('message', message)
        row('Reload clipboard', 'retry', 'view-refresh')


if __name__ == '__main__':
    main()

