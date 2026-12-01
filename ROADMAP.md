# Roadmap

This is a working list, not a promise. Items move when a real build exposes a
problem, which is how most of the entries below got here.

## Shipped

- Shared image-servicing helpers (`scripts/image-common.ps1`): one log format,
  a fatal disk-space gate, ownership-aware mount/hive cleanup, and oscdimg
  resolution with a pinned SHA256.
- ISO and image validation gates: oscdimg exit code, output size, DISM
  `/CheckIntegrity`, and a read-only mount check before publishing.
- Transactional Nano boot-image replacement: the new boot.wim is exported and
  verified before it replaces the original.
- Latest cumulative update: catalog requests retry, and every downloaded `.msu`
  must have a valid Microsoft Authenticode signature before DISM sees it.
- Gaming first boot: a failed run no longer writes the completion marker, so the
  payload retries on the next boot, up to three attempts.
- Local GUI: stderr is shown in the log pane, and cancelling dismounts the
  images the cancelled build left behind.
- Workflow concurrency: a second dispatch waits instead of racing a build that
  is already halfway through.

## Next

- Verify `release_detector.py` with unit tests; it is the only Python entry
  point without coverage.
- Pin GitHub Actions to commit SHAs instead of major tags.
- Add an end-to-end test for the GUI cancel path against a fake builder.
- Replace the oscdimg hash pin with a signature check once a signed copy can be
  fetched from a stable Microsoft endpoint (the symbol-server copy is unsigned).

## Not planned

- Bypassing Windows activation or licensing.
- Shipping a generic driver-injection framework: drivers belong to the machine,
  not to a redistributable image.
- Replacing DISM or oscdimg with custom reimplementations.

