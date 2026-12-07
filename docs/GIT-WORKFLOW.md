# Git workflow — TumNenh

For the team. Matches the notes in `Git Control.pdf`, extended with the parts that decide whether someone loses their work.

Repo: `https://github.com/DaemonAchero/TumNenh.git`
Work branch: `feature/backend-skeleton` (default branch is `main`, which still holds only the initial `skeleton` commit)

---

## TL;DR — paste this to the team

```powershell
# first time only
git clone https://github.com/DaemonAchero/TumNenh.git
cd TumNenh
git switch feature/backend-skeleton

# every day, before you start and before you push
git status
git pull --rebase --autostash
```

If `git status` shows changes you are not ready to commit, the `--autostash` in that pull already protects them. Nothing in this document deletes uncommitted work. The commands that do delete it are listed in §6 and are the only ones you must never type.

---

## 1. One-time setup on each machine

1. Clone the repo.

   ```powershell
   git clone https://github.com/DaemonAchero/TumNenh.git
   cd TumNenh
   ```

2. Switch to the working branch. `git switch` guesses the remote branch with the same name.

   ```powershell
   git switch feature/backend-skeleton
   ```

   If it complains that the branch does not exist, the clone is old — fetch first:

   ```powershell
   git fetch origin
   git switch -c feature/backend-skeleton --track origin/feature/backend-skeleton
   ```

3. Set your identity once, and make pulls rebase by default so you never create junk merge commits.

   ```powershell
   git config --global user.name "Your Name"
   git config --global user.email "you@example.com"
   git config --global pull.rebase true
   git config --global rebase.autoStash true
   ```

   With those two set, plain `git pull` is already safe and `--autostash` becomes implicit.

4. Install the backend so the repo is runnable.

   ```powershell
   cd backend
   composer install
   copy .env.example .env
   php artisan key:generate
   ```

5. Confirm where you are before touching anything.

   ```powershell
   git status
   git branch --show-current
   ```

   You want `feature/backend-skeleton`. If it says `main`, `git switch feature/backend-skeleton` first. Commits on `main` will not be seen by anyone until they are merged, and merging from a stale `main` is how people lose an afternoon.

---

## 2. The daily loop

Run this in order. The order is the whole point.

1. **Look before you pull.**

   ```powershell
   git status
   git log --oneline -n 5
   ```

2. **Pull with your work protected.**

   ```powershell
   git pull --rebase --autostash
   ```

   What this does: stashes your uncommitted edits, fetches, replays your commits on top of the new ones, then restores your edits. If the replay conflicts it stops and tells you — see §4.

3. **See what arrived.**

   ```powershell
   git log --oneline HEAD@{1}..HEAD
   ```

   That is "commits that came in during the pull". `HEAD@{1}` is where you were before it.

4. **Re-sync dependencies if the lock file moved.**

   ```powershell
   git diff --name-only HEAD@{1} HEAD | Select-String composer.lock
   ```

   If it prints a match, run `composer install` in `backend/`. If it prints nothing, skip.

5. **Work, then commit small.**

   ```powershell
   git add backend/app/Http/Controllers/Api/Owner/
   git commit -m "feat(owner): reject orders outside delivery radius" -m "Adds the radius check to OwnerOrderController::accept and a 422 path."
   ```

6. **Push your branch when a chunk is done.**

   ```powershell
   git push
   ```

   `-u` is only needed the first time on a brand-new branch:

   ```powershell
   git push -u origin feature/owner-radius
   ```

**Pull before you start work, not after.** Pulling after two hours of edits is where conflicts come from. Pulling on a clean tree is a no-op you will never notice.

---

## 3. How to see the diff

| What you want | Command |
|---|---|
| Uncommitted edits, not staged | `git diff` |
| Uncommitted edits, staged | `git diff --staged` |
| Everything since your last commit | `git diff HEAD` |
| Which files changed, no line noise | `git diff --stat` |
| Just the file names | `git diff --name-only` |
| One file only | `git diff backend/routes/api.php` |
| One folder only | `git diff -- backend/app/Http/Controllers/Api/Driver/` |
| What your branch adds over main | `git diff main...HEAD` |
| Files your branch adds over main | `git diff main...HEAD --stat` |
| What is on the remote that you do not have yet | `git log --oneline HEAD..origin/feature/backend-skeleton` |
| What you have that the remote does not | `git log --oneline origin/feature/backend-skeleton..HEAD` |
| Compare your tree to the remote branch, before pulling | `git diff origin/feature/backend-skeleton` |
| A past commit | `git show 3cae958` |
| A past commit, names only | `git show 3cae958 --stat` |

`git diff` outside of git — in VS Code — is the source-control panel: click a file, it shows the same diff with colours. Same commands, less typing.

**Reviewing a teammate before it lands.** Fetch their branch without switching to it:

```powershell
git fetch origin
git diff main...origin/feature/owner-radius
git log --oneline main..origin/feature/owner-radius
```

---

## 4. When it conflicts

A conflict means two people edited the same lines. It is not data loss — git stops and asks, it never silently picks a side.

1. **See what is conflicted.**

   ```powershell
   git status
   ```

   Files under `Unmerged paths` contain markers:

   ```text
   <<<<<<< HEAD
   your version
   =======
   their version
   >>>>>>> origin/feature/backend-skeleton
   ```

2. **Fix the file by hand** — keep one side, or merge both — and delete the three marker lines.

3. **Mark it resolved and continue.**

   ```powershell
   git add backend/routes/api.php
   git rebase --continue
   ```

4. **If it goes sideways, back out.** This returns you to the exact state before the pull, your work intact.

   ```powershell
   git rebase --abort
   ```

   Then ask the other author to look at it with you. Two minutes of talking beats an hour of guessing.

**The one conflict that is not a conflict:** `untracked working tree files would be overwritten by merge`. Someone added a file you also created locally but never committed. Git refuses to clobber it. Rename yours (`mv file.php file.local.php`), pull, then compare and merge by hand. Do not delete it.

---

## 5. Getting work back

Nothing here is exotic. Git keeps it for weeks.

1. **I stashed and forgot.**

   ```powershell
   git stash list
   git stash pop
   ```

   Pop takes the newest (`stash@{0}`). For an older one: `git stash pop stash@{2}`. `pop` removes it from the list; `apply` keeps a copy. Use `apply` when you are nervous.

2. **I committed on the wrong branch.**

   ```powershell
   git branch fix/where-i-meant-to-be
   git reset --hard HEAD~1          # only on the branch you are leaving, and only if that branch is yours
   git switch fix/where-i-meant-to-be
   ```

   Safer version if the commit is already pushed — copy it without rewriting history:

   ```powershell
   git switch -c fix/where-i-meant-to-be
   git cherry-pick <sha>
   ```

3. **I deleted something and do not see it in the log.**

   ```powershell
   git reflog
   ```

   Every move HEAD made, including ones you regret. Find the good `HEAD@{n}` and:

   ```powershell
   git switch -c rescue HEAD@{7}
   ```

   Your work is on `rescue` and nothing was lost.

4. **`git stash` says "No stash entries".** The stash is per-machine and never pushed. If the work was never stashed and never committed, and you ran something from §6, go to `git reflog` — commits survive; only uncommitted edits can be truly gone.

---

## 6. Never type these

Each one destroys uncommitted work with no confirmation and no undo outside `reflog`:

| Command | What it eats |
|---|---|
| `git reset --hard` | Every uncommitted edit, everywhere |
| `git clean -fd` | Every untracked file — new files you never added |
| `git checkout .` / `git restore .` | Every uncommitted edit (this is the risk in the original notes) |
| `git push --force` on a shared branch | Everyone else's commits on that branch |
| `git branch -D <name>` | That branch's unmerged commits |

If someone pastes one of these into the group chat as a "fix", ask what it is for before running it.

Force-push is legitimate in exactly one case: your own branch that nobody else has based work on. Then use `--force-with-lease`, which refuses if the remote moved since your last fetch.

---

## 7. Commit messages

`type: short summary` — the types from the notes:

| Type | Use for |
|---|---|
| `feat` | new endpoint, new behaviour |
| `fix` | bug fix |
| `docs` | README, comments, this file |
| `refactor` | same behaviour, cleaner code |
| `style` | whitespace, formatting only |
| `test` | tests |

Subject in the imperative, under ~72 characters. Second `-m` for the reason:

```powershell
git commit -m "fix(backend): send charset on JSON responses" -m "Khmer store names rendered as question marks in clients that default to ANSI when the content type has no charset parameter."
```

One logical change per commit. A commit that touches the owner controller, the driver controller, and the README is three commits someone squashed into one — which is fine to write, and miserable to review or revert.

---

## 8. What is never in git

These are ignored, which means **a pull cannot overwrite them**. Verified against the repo's `.gitignore`:

| Path | Why |
|---|---|
| `backend/.env` | Secrets and machine-specific config |
| `backend/vendor/` | Rebuilt by `composer install` |
| `backend/storage/app/local/*.json` | Your local orders, tokens, addresses |
| `backend/bootstrap/cache/*.php` | Generated |

If a pull ever appears to reset your `.env` or your local order state, it did not — something else did, or you deleted `storage/app/local/` yourself. Those files are not tracked.

The counterpart: anything you *need* to keep must be committed. A file in `storage/app/local/` is not backed up by the repo.

---

## 9. Team lead duties

1. Create the repo once, push `main` with the initial commit. Done.
2. Keep work on `feature/*` branches. Merge through pull requests so nothing lands unreviewed.
3. Before merging a PR, check out the branch mentally: `git diff main...origin/<branch> --stat`. If it touches forty files for a one-line fix, ask why.
4. After merging, tell the team to pull. A merged PR reaches nobody until they fetch.
5. Revert, do not patch forward, when a merge breaks the build:

   ```powershell
   git revert <sha>
   ```

   That adds a commit undoing the bad one and keeps history honest. `git reset --hard` on a shared branch rewrites what everyone else already has.

6. Tag the points you can return to:

   ```powershell
   git tag backend-skeleton-v1
   git push origin backend-skeleton-v1
   ```
