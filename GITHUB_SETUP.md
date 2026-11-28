# Publishing this repository on GitHub

The repository is already prepared locally at:

```
zeta7-github/zeta7-conditional-obstruction/
```

It is about 4 MB, with no file above 100 MB, so **no Git LFS is needed**.
Before pushing, replace the placeholder `<your-username>` in `CITATION.cff`
(and, if you like, in `README.md`).

## 1. Create an empty repository on GitHub

1. Go to <https://github.com/new>.
2. Repository name: `zeta7-conditional-obstruction` (or another name).
3. Visibility: **Public** (for a preprint/reproducibility package).
4. Do **not** initialize with README, `.gitignore`, or license — this local
   repository already has them.
5. Click **Create repository**.

## 2. Initialize and commit locally

From the directory `zeta7-github/zeta7-conditional-obstruction`:

```bash
git init -b main
git config user.name "Zhenqi Liu"
git config user.email "liuzq2706@gmail.com"
git add .
git status                 # check the file list; should be ~60 files, ~4 MB
git commit -m "Paper v1.6: conditional obstruction to the Hankel-Gram approach to zeta(7)"
```

## 3. Connect the remote and push

Replace `<your-username>` with your GitHub username:

```bash
git remote add origin https://github.com/rlylz2007/zeta7-conditional-obstruction.git
git push -u origin main
```

GitHub will ask for authentication. Use a **personal access token** (or the
GitHub Desktop / VS Code GitHub integration) — never paste a password into the
repository or a plain file.

## 4. After pushing

- Confirm the **Actions** tab: the `verify` workflow should run
  `python verify/verify_ancillary.py` and pass (14/14).
- Add the arXiv link to `README.md` after the preprint is announced.
- Optional: create a **release**:
  ```bash
  git tag -a v1.6 -m "Preprint v1.6"
  git push origin v1.6
  ```
  Then on GitHub: **Releases → Draft a new release → choose tag v1.6**.
- Optional: connect the release to Zenodo to obtain a DOI; see
  `DATA_AVAILABILITY.md` for the full-data archive plan.

## 5. What not to push

- The full raw datasets (e.g. the 31 MB `wsplit_2600.json`) — use Zenodo.
- Local logs, build caches, credentials, browser profiles, or the
  `paper/tectonic/` binary.
- The journal cover letter or submission checklist (kept in the private
  workspace).

## 6. If you prefer GitHub CLI (`gh`)

If `gh` is installed and authenticated:

```bash
cd zeta7-github/zeta7-conditional-obstruction
gh repo create zeta7-conditional-obstruction --public --source=. --remote=origin --push
```

The environment used to prepare this package did not have `gh` installed, so
the commands in §2–3 are the tested path.
