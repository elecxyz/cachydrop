# OpenDrop compatibility patches

CachyDrop builds a private OpenDrop 0.13.0 virtual environment and applies the
patches in this directory. They are source changes, not generated runtime data,
and are reapplied whenever `scripts/setup.sh` recreates the environment.

These patches modify GPL-3.0-covered OpenDrop source and are distributed under
GPL-3.0. OpenDrop authorship and provenance are recorded in
`../THIRD_PARTY_NOTICES.md`; the full licence text is in `../LICENSE`.

The authoritative application order is in `scripts/setup.sh`.

## Receiver patches

### `opendrop-ios26-airdrop.patch`

Adds support for chunked `/Discover` and `/Ask` request bodies, accepts the
`application/x-dvzip` media type used by current iOS versions, decodes dvzip to
ODC cpio, and buffers uploads to disk before extraction.

### `opendrop-recv-window.patch`

Enlarges the HTTPS receive buffer and delays `100 Continue` until the receiver
is ready to consume the request body. This prevents the initial AWDL burst from
collapsing the advertised TCP receive window.

### `opendrop-chunk-reader.patch`

Reads each declared HTTP chunk completely before consuming its terminator.
Short socket reads are normal on AWDL and must not be mistaken for complete
chunks.

### `opendrop-mdns-reannounce.patch`

Re-announces the registered `_airdrop._tcp` service at a fixed interval without
restarting the HTTPS server. Repetition is necessary because multicast packets
can miss the short periods when two AWDL peers share a channel.

### `opendrop-ask-confirm.patch`

Adds an optional confirmation hook for incoming transfers. CachyDrop's desktop
receiver accepts transfers during an explicitly started receive window.

### `opendrop-received-hook.patch`

Runs `AIRDROP_RECEIVED` only after the archive has been read and extracted
successfully. The hook receives the extraction directory as its first argument
and a NUL-delimited file list on standard input. CachyDrop uses it to tidy the
result and post a KDE notification.

### `opendrop-stable-receiver.patch`

Persists one 48-bit Bonjour service identifier in
`~/.opendrop/service_id`, adds the `--hostname` option used for
`cachydrop.local`, and turns SIGTERM into an orderly shutdown. Stable identity
and Bonjour goodbye records prevent stale receiver entries from accumulating
on iOS after restarts or USB re-enumeration.

## Sender and discovery patches

These are retained for the experimental `find` and `send` commands even though
the Plasma integration is primarily a receiver.

### `opendrop-py314-send.patch`

Updates removed Python, Pillow, and libarchive APIs: modern SSL context
construction, `Image.Resampling.LANCZOS`, and current `ArchiveEntry` ownership.

### `opendrop-mdns-repeat.patch`

Sends `_airdrop._tcp` browse queries at a steady interval instead of relying on
the normal exponential backoff, which is too sparse for a lossy single-radio
AWDL link.

### `opendrop-find-report.patch`

Writes discovery results before browser shutdown, updates the report after each
discovery, and uses an atomic replace so the send command cannot read a partial
or stale file.

### `opendrop-tls-keylog.patch`

Honours `SSLKEYLOGFILE` for optional local packet analysis. It is inert unless
the variable is explicitly set. TLS key logs are sensitive runtime artefacts
and are excluded from source control.

### `opendrop-upload-arms.patch`

Adds modern upload framing and makes the `/Ask` and `/Upload` requests share one
transfer UUID. It supports the dvzip container and current AirDrop request
headers. Diagnostic multi-arm behaviour remains available through
`OPENDROP_UPLOAD_ARMS`; the normal path uses one known-compatible arm.

## Additional patch

`opendrop-threaded-server.patch` documents the standalone threaded-server
change used during development. Equivalent behaviour is included by the active
patch set; `scripts/setup.sh` is the source of truth for what is installed.

## Reproducibility check

After setup, every applied patch should pass a reverse check against the virtual
environment. Rebuilding from scratch is the strongest verification:

```sh
./scripts/setup.sh
.venv-opendrop/bin/opendrop --help
```

Do not publish `~/.opendrop`, receiver logs, packet captures, received files, or
TLS key logs with the source tree.
