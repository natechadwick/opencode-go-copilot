# Fork workflow

This fork (`natechadwick/opencode-go-copilot`) is installed in local VS Code and
used to validate fixes before they are offered upstream
(`OnesoftQwQ/opencode-go-copilot`).

## Remotes

| Remote     | URL                                                  | Purpose            |
| ---------- | ---------------------------------------------------- | ------------------ |
| `origin`   | `https://github.com/natechadwick/opencode-go-copilot` | your fork          |
| `upstream` | `https://github.com/OnesoftQwQ/opencode-go-copilot`   | original project   |

## Branches

| Branch      | Contents                                                      |
| ----------- | ------------------------------------------------------------- |
| `master`    | Clean mirror of `upstream/master`. Never commit here.         |
| `fork-main` | `master` + fork-only tooling + merged fix branches. This is what gets installed locally. |
| `fix/*`, `feat/*` | Topic branches, created from `upstream/master` (never from `fork-main`). |

Fork-only files (`scripts/install-local.sh`, `.github/workflows/fork-ci.yml`,
this document) live only on `fork-main`. Because topic branches start from
`upstream/master`, they stay out of upstream PRs.

## Day to day

```bash
# 1. Sync the mirror and fork-main
git fetch upstream
git checkout master && git merge --ff-only upstream/master && git push origin master
git checkout fork-main && git merge upstream/master && git push origin fork-main

# 2. Start a fix (from upstream, so the branch is upstream-PR-clean)
git checkout -b fix/my-fix upstream/master
# ... edit, `npm run compile && npm test`, update docs per AGENTS.md ...
git push -u origin fix/my-fix

# 3. Validate on the fork: open a PR  fix/my-fix -> fork-main  (fork repo!)
gh pr create --repo natechadwick/opencode-go-copilot --base fork-main --head fix/my-fix
# Fork CI runs; merge when green.

# 4. Install the merged result locally
git checkout fork-main && git pull origin fork-main
scripts/install-local.sh        # then reload the VS Code window

# 5. When it has proven itself, send the same branch upstream
gh pr create --repo OnesoftQwQ/opencode-go-copilot --base master \
  --head natechadwick:fix/my-fix
```

Upstream PRs use the topic branch directly, so they contain only the fix. If
upstream asks for changes, push to the topic branch; then merge it into
`fork-main` again so the installed build matches.

Upstream's `AGENTS.md` rules apply to upstream PRs: compile must pass and
`docs/reference.md`, `docs/architecture.md` and `docs/build.md` must be updated
with code changes. Follow its PR title/body template (section 7).

## Notes

- The fork's `release.yml`, `check-models.yml` and `sync-master-to-dev.yml`
  inherit from upstream. They need secrets (`VSCE_PAT`, `OPENCODE_API_KEY`)
  that the fork does not have, so they will fail or no-op. Disable them in the
  fork's Actions settings if the noise bothers you.
- Marketplace auto-update can replace the fork build. Disable auto-update for
  this extension in VS Code.
- If you ever need to roll back: `code --uninstall-extension OnesoftQwQ.opencode-go-copilot-provider`
  and reinstall from the Marketplace.
