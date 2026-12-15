## What changed

Describe the change and why it was needed.

## Verification

Tick each box you ran. If a check does not apply, say why.

- [ ] `make lint` passes
- [ ] `make build` succeeds and produces `build/src/main.pdf`
- [ ] `make package PROFILE=none` succeeds
- [ ] `make package PROFILE=arxiv` succeeds (required when `scripts/package.sh` changed)

## Notes for the reviewer

Call out anything that needs a close look: license or `REUSE.toml` changes, workflow permission changes, or behaviour that is hard to test locally.
