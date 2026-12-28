"""Safe exact replacing, also for files with CRLF line ends. From Python:   from edit import edit; edit(path, [(old, new), ...])
Every `old` must occur exactly once, else nothing is written. Line ends of the file stay as they were."""


def edit(path, pairs):
    s = open(path, encoding='utf8', newline='').read()
    crlf = '\r\n' in s
    s = s.replace('\r\n', '\n')
    for old, new in pairs:
        assert s.count(old) == 1, (path, 'found', s.count(old), 'times', old[:80])
        s = s.replace(old, new)
    open(path, 'w', encoding='utf8', newline='').write(s.replace('\n', '\r\n') if crlf else s)
