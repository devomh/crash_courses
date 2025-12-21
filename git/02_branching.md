# Module 2: Branching & Merging

## 🎯 The Goal
You are working on a stable website. You have a crazy idea to rewrite the navigation bar, but you're not sure if it will work. You don't want to break the working website while you experiment.

**Solution:** Create a parallel universe (Branch).

## 1. What is a Branch?
A branch is simply a movable pointer to a commit. The default branch is usually called `main` or `master`.

```mermaid
gitGraph
    commit id: "Initial"
    commit id: "Feature A"
    branch experiment
    checkout experiment
    commit id: "Try new nav"
    checkout main
    commit id: "Hotfix bug"
```

In the diagram above, `main` moved forward with a bug fix, while `experiment` went a different direction.

## 2. Creating and Switching
### Scenario: The Experimental Feature
You want to try a new "dark mode" feature.

```bash
# Create and switch in one command (modern git)
git switch -c dark-mode

# OR the old way
git checkout -b dark-mode
```

Now, any commits you make ONLY exist in the `dark-mode` universe. The `main` branch remains untouched.

1.  Make a change: `echo "Dark Mode: ON" >> settings.txt`
2.  Commit: `git commit -am "Enable dark mode"`

## 3. Merging (The Reunion)
The experiment worked! You want to bring those changes back into `main`.

1.  **Switch back** to the receiver branch:
    ```bash
    git switch main
    ```
2.  **Merge** the giver branch:
    ```bash
    git merge dark-mode
    ```

### Fast-Forward vs. Merge Commit
*   **Fast-Forward:** If `main` hasn't changed since you branched off, Git simply moves the `main` pointer forward. No drama.
*   **3-Way Merge:** If `main` *did* change (someone fixed a bug while you were working), Git creates a new "Merge Commit" joining the two histories.

## 4. Conflict Resolution (The Boss Fight)
Sometimes, two branches change the **same line** of the **same file**. Git panics and asks you to pick a winner.

### Scenario: The Clash
*   `main` changes line 1 of `menu.txt` to "Home | Contact".
*   `feature` changes line 1 of `menu.txt` to "Home | About".

When you merge:
```bash
CONFLICT (content): Merge conflict in menu.txt
Automatic merge failed; fix conflicts and then commit the result.
```

### How to Fix
Open the file. You will see:
```text
<<<<<<< HEAD
Home | Contact
=======
Home | About
>>>>>>> feature
```
1.  **Edit the file:** Delete the markers (`<<<<`, `====`, `>>>>`) and choose the text you want (or combine them).
2.  **Stage:** `git add menu.txt`
3.  **Commit:** `git commit` (no need for `-m`, Git provides a default merge message).

---
## 🧠 Exercises

### Exercise 1: Your First Branch
1.  Create a branch called `marketing`: `git switch -c marketing`
2.  Verify you're on it: `git branch` (the `*` shows current branch)
3.  Add a file: `echo "Special offer!" > promo.txt`
4.  Commit: `git add promo.txt && git commit -m "Add promotional content"`
5.  Switch back to `main`: `git switch main`
6.  Notice `promo.txt` disappears! Run `ls` to confirm.
7.  Switch back: `git switch marketing` (it reappears!)
8.  Go back to main and merge: `git switch main && git merge marketing`
9.  Check the file is now in main: `ls`
10. Delete the branch: `git branch -d marketing`

### Exercise 2: Understanding Fast-Forward
1.  Check your log: `git log --oneline --graph`
2.  Create a branch: `git switch -c experiment`
3.  Make 2 commits:
    ```bash
    echo "Test 1" > test1.txt
    git add test1.txt && git commit -m "Add test 1"

    echo "Test 2" > test2.txt
    git add test2.txt && git commit -m "Add test 2"
    ```
4.  Switch to main: `git switch main`
5.  Merge: `git merge experiment`
6.  Check log: `git log --oneline --graph` (Notice: straight line, no merge commit)
7.  This was a **fast-forward** merge!

### Exercise 3: Creating a Merge Commit
1.  Create branch: `git switch -c feature-a`
2.  Modify a file: `echo "Feature A change" >> README.md`
3.  Commit: `git commit -am "Add feature A"`
4.  Switch back to main: `git switch main`
5.  Make a DIFFERENT change: `echo "Main branch update" >> notes.txt`
6.  Commit: `git add notes.txt && git commit -m "Update notes on main"`
7.  Now merge: `git merge feature-a`
8.  Check log: `git log --oneline --graph --all`
9.  You'll see a merge commit with two parent branches!

### Exercise 4: Conflict Resolution Practice
Let's intentionally create and resolve a conflict:

1.  **Setup:**
    ```bash
    git switch main
    echo "Contact: email@example.com" > contact.txt
    git add contact.txt && git commit -m "Add contact info"
    ```

2.  **Branch A changes the same line:**
    ```bash
    git switch -c update-email
    echo "Contact: newemail@example.com" > contact.txt
    git commit -am "Update to new email"
    ```

3.  **Branch main also changes it:**
    ```bash
    git switch main
    echo "Contact: support@example.com" > contact.txt
    git commit -am "Update to support email"
    ```

4.  **Create conflict:**
    ```bash
    git merge update-email
    # CONFLICT!
    ```

5.  **Resolve:**
    - Open `contact.txt` in your editor
    - You'll see:
    ```text
    <<<<<<< HEAD
    Contact: support@example.com
    =======
    Contact: newemail@example.com
    >>>>>>> update-email
    ```
    - Decide which to keep (or combine them)
    - Remove the markers (`<<<<`, `====`, `>>>>`)
    - Save the file

6.  **Complete merge:**
    ```bash
    git add contact.txt
    git status  # Shows "All conflicts fixed"
    git commit  # Completes the merge
    ```

### Exercise 5: Visualizing Branches
Practice using visualization commands:

1.  `git log --oneline --graph --all --decorate`
2.  Create an alias for this long command:
    ```bash
    git config --global alias.tree "log --oneline --graph --all --decorate"
    ```
3.  Now you can just run: `git tree`

### Challenge Exercise: Multi-Branch Workflow
Simulate a real project with multiple features:

1.  Create and switch to `feature-login`: `git switch -c feature-login`
2.  Add file: `echo "Login page" > login.html` and commit
3.  Switch to main and create `feature-signup`: `git switch main && git switch -c feature-signup`
4.  Add file: `echo "Signup page" > signup.html` and commit
5.  Merge both into main:
    ```bash
    git switch main
    git merge feature-login
    git merge feature-signup
    ```
6.  View the final tree: `git tree`
7.  Clean up: `git branch -d feature-login feature-signup`

---

## 🎓 Checkpoint
Before moving to Module 3, make sure you can:
- [ ] Create and switch between branches
- [ ] Understand the difference between fast-forward and merge commits
- [ ] Identify when a merge conflict will occur
- [ ] Resolve merge conflicts manually
- [ ] Visualize branch history with `git log --graph`
- [ ] Delete branches after merging

**Common Mistakes to Avoid:**
- Forgetting which branch you're on (always check `git branch`)
- Trying to merge while you have uncommitted changes
- Deleting a branch before merging it

**Next:** [Module 3: Remotes & Syncing](03_remotes.md)
