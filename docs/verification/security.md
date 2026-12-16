# Security audit

## Verified controls

| Surface | Control and evidence |
| --- | --- |
| Repository | The current tree contains the applet, scripts and required sources directly. Personal backup files are excluded. Upstream GPL text and original commits are retained. The private, complete pre-migration backup was restore-verified. |
| Desktop deployment | Uses user XDG paths and KPackage identities. Project operations serialize through an advisory lock. The disposable desktop exercised rollback, preference restore and purge. Project code leaves unrelated KDE config keys alone. |
| Bridge | The service binds to loopback. It protects mutating routes and private data with an owner-only token. The suite covers authorization, content validation, path containment, token rotation and request handling. The worker pool limits pending requests. |
| QML and services | Missing optional providers are scoped to separate loads. Private module and D-Bus calls remain feature-specific. Clipboard is opt-in and read only on its page. The visible clipboard cache is invalidated when leaving it. |
| Data and subprocesses | Weather uses HTTPS, validates the geocoding response, and no longer writes the selected city to its own log. Configure `VIRTUALNOTCH_WALLPAPER_SCRIPT` explicitly for a trusted user hook. The default uses KDE’s wallpaper tool. Web or wallpaper failures keep the rest of the overlay available. |

The local bridge’s public health endpoint returns version, status and Python
D-Bus availability. It is meant for the desktop user and installation
checks. A process already running as that desktop user can read the user’s
own files and IPC metadata. The token does not isolate mutually untrusted
processes running with that same user identity.

## Remaining work

- Historical commits already present on public main still contain personal
  settings. The candidate omits them from its current tree. Altering public
  history requires separate authorization. No recognizable credentials were
  found in the targeted history scan, which is not a full secret audit.
- Filesystem permissions are checked on managed final paths. Same-user races
  and the remaining fixed Plasma scripting interop are outside the evidence
  gathered from the regression suite.
- Current KDE native audio types register at runtime but some foreign types are
  unresolved by static tooling on the available Qt build. The validation
  script reports those diagnostic exceptions explicitly.
- Verify third-party artwork provenance and the KDE Store upload flow before
  publishing. The GPL text and credits are included in the artifacts.
- Weather sends the configured city to the Open-Meteo geocoder and coordinates
  to the forecast endpoint. Weather data attribution and service terms apply.
  See [Open-Meteo terms](https://open-meteo.com/en/terms) and
  [data license](https://open-meteo.com/en/license).
