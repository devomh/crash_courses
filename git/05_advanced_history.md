# Module 5: Advanced History Manipulation

## 🎯 The Goal
Maintain a professional, linear history. Avoid the "Merge Knot" and learn how to surgically move commits between branches.

## 1. Rebasing: The Clean Path
When you merge, you create a "Merge Commit." When you rebase, you "replay" your commits on top of the latest version of another branch.

```mermaid
graph TD
    subgraph Merge
        M1(A) --> M2(B)
        M2 --> M3(C)
        M2 --> M4(D - feature)
        M3 --> M5(Merge Commit)
        M4 --> M5
    end
    
    subgraph Rebase
        R1(A) --> R2(B)
        R2 --> R3(C)
        R3 --> R4(D' - feature)
    end
```

### Scenario: Keeping Up with Main
You've been working on `feature` for 3 days. `main` has moved forward. You want your feature to look like it started *today*.

```bash
git switch feature
git rebase main
```
*   **Result:** Git takes your commits, sets them aside, moves your branch to the end of `main`, and then reapplies your commits one by one.

**⚠️ The Golden Rule:** NEVER rebase branches that have been pushed to a shared repository. You are rewriting history, which breaks things for everyone else.

## 2. Interactive Rebase (Squashing)
### Scenario: Cleaning up the mess
You have 5 commits like "fix", "fix again", "typo", "actually works". You want to merge them into one clean "Implement Search Feature" commit before your PR is reviewed.

```bash
git rebase -i HEAD~5
```
An editor opens. Change `pick` to `squash` (or `s`) for the commits you want to merge into the one above them.

## 3. Cherry-Picking
### Scenario: The Specific Fix
You see a great bug fix on the `experimental` branch, but you don't want the other 50 unstable features on that branch.

```bash
git cherry-pick <commit-hash>
```
*   **Result:** Git copies only that specific commit and applies it to your current branch.

## 4. The Safety Net: Reflog
"I did a hard reset and lost everything!"
Actually, Git rarely deletes anything. It just loses the pointer.

```bash
git reflog
```
This shows a history of where your `HEAD` has been in the last 30 days. Find the hash from *before* your mistake and:
```bash
git reset --hard <hash-from-reflog>
```

---
## 🧠 Exercise
1.  Create a branch `test-rebase`.
2.  Add a commit.
3.  Go to `main`, add a different commit.
4.  Go back to `test-rebase` and run `git rebase main`.
5.  Run `git log --oneline --graph --all` to see the linear history.
