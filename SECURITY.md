# Security

Please report security problems privately, through
[a security advisory](https://github.com/aditya-gupta-dev/marrow/security/advisories/new), and not in
an issue. Only the latest version gets fixes.

What is worth knowing when judging a problem:

- marrow runs as you, without extra rights. Its two sockets in `$XDG_RUNTIME_DIR` can be used by your
  own user only. Any program you run can press marrow's buttons and add components, as it could
  already control your session in other ways.
- It reads what other programs send: notifications, device and network names, window titles, and the
  lines components write. Any of those making marrow crash, hang or show something misleading is a bug
  worth reporting.
- Wi-Fi passwords and Bluetooth codes pass through it on their way to NetworkManager and BlueZ. It does
  not store or log them.
- Blood's ownership checker has known gaps, so memory errors are less likely, not impossible.
