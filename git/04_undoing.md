# Module 4: Undoing & Resetting

## 🎯 The Goal
"Oops."
You committed to the wrong branch. You deleted a file by accident. You wrote a terrible commit message. Git has an Undo button (actually, it has about five).

## 1. The Small Fix (Amend)
### Scenario: The Typo
You just committed "Fixxed bug #123". The double 'x' is annoying you. You haven't pushed yet.

```bash
git commit --amend -m "Fixed bug #123"
```
This replaces the last commit with a new one. **Warning:** Never do this if you have already pushed to a shared branch!

## 2. The Time Machine (Reset)
Moving the `HEAD` pointer backward in time.

```mermaid
gitGraph
    commit id: "A"
    commit id: "B"
    commit id: "C (Bad)"
```

You want to go back to commit "B".

### Soft Reset (The Gentle Undo)
Moves HEAD back, but keeps your changes staged (green).
```bash
git reset --soft HEAD~1
```
*   *Result:* Commit "C" is gone, but the code from "C" is sitting in your staging area, ready to be committed again.

### Mixed Reset (The Default)
Moves HEAD back, keeps changes in working directory (unstaged).
```bash
git reset HEAD~1
```
*   *Result:* Commit "C" is gone, code is in your folder but not staged.

### Hard Reset (The Nuclear Option)
Destroys everything. Moves HEAD back and wipes the changes.
```bash
git reset --hard HEAD~1
```
*   *Result:* It's as if commit "C" never happened. **Dangerous.**

## 3. The Safe Undo (Revert)
If you have already pushed, `reset` is bad (it rewrites history). Use `revert` instead.
It creates a *new* commit that does the exact opposite of the bad commit.

```bash
git revert <commit-hash>
```
*   *Result:* "Revert 'Bad Commit'". History moves forward, but the effect is undone.

## 4. The Clipboard (Stash)
### Scenario: Context Switch
You are messy coding on `feature-A`. Boss asks for a quick fix on `main`. You aren't ready to commit.

1.  **Save unfinished work:**
    ```bash
    git stash
    ```
    (Your directory is now clean!)
2.  **Switch branches, fix bug, commit.**
3.  **Come back:**
    ```bash
    git switch feature-A
    git stash pop
    ```
    (Your messy work reappears!)

---
## 🧠 Exercises

### Exercise 1: Amending Commits
Practice fixing your most recent commit:

1.  **Make a commit with a typo:**
    ```bash
    echo "Hello World" > greeting.txt
    git add greeting.txt
    git commit -m "Add greetting file"  # Oops, typo!
    ```

2.  **Fix the message:**
    ```bash
    git commit --amend -m "Add greeting file"
    git log --oneline  # Check the message is fixed
    ```

3.  **Amend to add forgotten file:**
    ```bash
    echo "Goodbye" > farewell.txt
    git add farewell.txt
    git commit --amend --no-edit
    # Both files now in the same commit!
    git show HEAD  # Verify both files are there
    ```

### Exercise 2: Understanding Reset Modes
Experience the three types of reset:

1.  **Setup - Make 3 commits:**
    ```bash
    echo "Version 1" > file.txt
    git add file.txt && git commit -m "Commit 1"

    echo "Version 2" > file.txt
    git commit -am "Commit 2"

    echo "Version 3" > file.txt
    git commit -am "Commit 3"

    git log --oneline  # See all 3 commits
    ```

2.  **Soft Reset (keep changes staged):**
    ```bash
    git reset --soft HEAD~1
    git status  # Changes from Commit 3 are staged!
    cat file.txt  # Still says "Version 3"
    git log --oneline  # Commit 3 is gone from history
    ```

3.  **Re-commit and try Mixed Reset:**
    ```bash
    git commit -m "Commit 3 again"
    git reset HEAD~1  # Same as --mixed
    git status  # Changes are unstaged now
    cat file.txt  # Still says "Version 3"
    ```

4.  **Hard Reset (destroy changes):**
    ```bash
    git reset --hard HEAD
    cat file.txt  # Back to "Version 2"!
    ```

### Exercise 3: Safe Undoing with Revert
When you've already pushed:

1.  **Make and "push" a bad commit:**
    ```bash
    echo "This breaks everything" > bug.txt
    git add bug.txt && git commit -m "Add critical bug"
    # Imagine you pushed this
    ```

2.  **Revert it:**
    ```bash
    git revert HEAD
    # An editor opens for commit message, save and close
    git log --oneline  # See both commits: the bad one AND the revert
    ls  # bug.txt is gone
    ```

3.  **Revert without opening editor:**
    ```bash
    echo "Another bug" > bug2.txt
    git add bug2.txt && git commit -m "Add another bug"
    git revert HEAD --no-edit
    ```

### Exercise 4: Mastering Stash
Practice saving and restoring work:

1.  **Basic stash:**
    ```bash
    echo "Work in progress" > wip.txt
    git add wip.txt
    echo "More changes" >> file.txt
    git status  # Staged and unstaged changes

    git stash
    git status  # Working directory clean!
    ls  # wip.txt is gone
    ```

2.  **View stashes:**
    ```bash
    git stash list
    # stash@{0}: WIP on main: <commit message>
    ```

3.  **Apply stash:**
    ```bash
    git stash pop
    ls  # wip.txt is back!
    git status  # Changes restored
    git stash list  # Stash is removed after pop
    ```

4.  **Multiple stashes:**
    ```bash
    echo "Stash 1" > stash1.txt
    git add stash1.txt
    git stash -m "Working on feature A"

    echo "Stash 2" > stash2.txt
    git add stash2.txt
    git stash -m "Working on feature B"

    git stash list
    # stash@{0}: On main: Working on feature B
    # stash@{1}: On main: Working on feature A
    ```

5.  **Apply specific stash:**
    ```bash
    git stash apply stash@{1}  # Apply feature A
    ls  # stash1.txt appears

    git stash list  # Both stashes still there (apply doesn't remove)
    ```

6.  **Clean up stashes:**
    ```bash
    git stash drop stash@{0}  # Remove one
    git stash clear  # Remove all
    ```

### Exercise 5: Unstaging Files
Practice removing files from staging area:

1.  **Stage some files:**
    ```bash
    echo "Keep" > keep.txt
    echo "Remove" > remove.txt
    git add keep.txt remove.txt
    git status  # Both staged
    ```

2.  **Unstage one:**
    ```bash
    git reset HEAD remove.txt
    git status
    # keep.txt: staged
    # remove.txt: unstaged
    ```

3.  **Unstage all:**
    ```bash
    git add remove.txt  # Stage it again
    git reset HEAD
    git status  # Nothing staged
    ```

### Exercise 6: Discarding Changes
DANGER ZONE - Practice carefully:

1.  **Modify a file:**
    ```bash
    echo "Bad changes" >> file.txt
    git status  # Modified
    ```

2.  **Discard changes:**
    ```bash
    git checkout -- file.txt
    # OR (modern git):
    git restore file.txt

    cat file.txt  # Changes are gone!
    ```

3.  **Discard all changes:**
    ```bash
    echo "Bad 1" > bad1.txt
    echo "Bad 2" > bad2.txt
    git status

    git restore .  # Restores all modified files
    # Note: Only works on tracked files
    ```

### Exercise 7: Reset vs Revert Decision Tree
Practice choosing the right undo method:

**Scenario A: Local commit, not pushed**
```bash
echo "Local only" > local.txt
git add local.txt && git commit -m "Local commit"
# Use reset
git reset --hard HEAD~1
```

**Scenario B: Pushed commit**
```bash
echo "Pushed" > pushed.txt
git add pushed.txt && git commit -m "Pushed commit"
# Imagine: git push
# Use revert
git revert HEAD --no-edit
```

**Scenario C: Wrong commit message, not pushed**
```bash
echo "File" > file.txt
git add file.txt && git commit -m "Wrong messge"
# Use amend
git commit --amend -m "Correct message"
```

### Challenge Exercise: Recovery Mission
Simulate a disaster and recover:

1.  **Create some commits:**
    ```bash
    echo "Important work" > important.txt
    git add important.txt && git commit -m "Important commit"
    IMPORTANT_HASH=$(git rev-parse HEAD)  # Save the commit hash
    echo "$IMPORTANT_HASH"
    ```

2.  **Accidentally destroy it:**
    ```bash
    git reset --hard HEAD~1
    git log --oneline  # Important commit is gone!
    ```

3.  **Panic! Then remember reflog:**
    ```bash
    git reflog
    # Find your "Important commit" entry
    ```

4.  **Recover it:**
    ```bash
    git reset --hard $IMPORTANT_HASH
    # OR
    git reset --hard HEAD@{1}

    ls  # important.txt is back!
    ```

---

## 🎓 Checkpoint
Before moving to Module 5, make sure you can:
- [ ] Amend the last commit message or add forgotten files
- [ ] Explain the difference between `--soft`, `--mixed`, and `--hard` reset
- [ ] Choose between `reset` and `revert` based on whether commits are pushed
- [ ] Use `git stash` to temporarily save work
- [ ] Unstage files without losing changes
- [ ] Discard unwanted changes to files

**Decision Tree:**
```
Need to undo?
├─ Not committed yet?
│  ├─ In staging? → git reset HEAD <file>
│  └─ In working dir? → git restore <file>
├─ Last commit, not pushed?
│  ├─ Fix message? → git commit --amend
│  └─ Remove entirely? → git reset --hard HEAD~1
└─ Commit pushed to shared branch?
   └─ git revert <commit>
```

**Common Mistakes to Avoid:**
- Using `reset --hard` when you've already pushed (breaks others' repos)
- Forgetting that `git stash` only saves *tracked* files
- Not checking `git status` before destructive operations

**Next:** [Module 5: Advanced History](05_advanced_history.md) (Optional) or [Module 8: Troubleshooting](08_troubleshooting.md)
