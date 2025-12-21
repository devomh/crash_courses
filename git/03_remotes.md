# Module 3: Remotes & Syncing

## 🎯 The Goal
Your hard drive crashes. Your laptop is stolen. Or, more optimistically, you want to code with a friend.
You need your code to live somewhere else too.

## 1. The Concept of "Remote"
A remote is just a version of your repository hosted on the internet (GitHub, GitLab, Bitbucket) or another network location.

```mermaid
graph LR
    Local[💻 Local Computer] -- push --> Remote[☁️ GitHub/Remote]
    Remote -- fetch/pull --> Local
    
    subgraph LocalRepo [Your Machine]
        L_Main[main]
        L_Origin[origin/main]
    end
    
    subgraph RemoteRepo [GitHub]
        R_Main[main]
    end
```

**Crucial Concept:** `origin/main` is a read-only pointer on your machine that tells you "Here is where the server was last time I checked."

## 2. Connecting
### Scenario: Going Online
You have your local `my_app`. You create an empty repository on GitHub.

```bash
# Add the link (we name it 'origin' by convention)
git remote add origin https://github.com/username/my_app.git

# Verify
git remote -v
```

## 3. Push (Upload)
Sending your commits to the cloud.

```bash
git push -u origin main
```
*   `-u`: Sets "upstream". It links your local `main` to the remote `main`. Next time, you can just type `git push`.

## 4. Fetch vs. Pull (Download)
This is where people get confused.

### Fetch
Downloads the data but **does not touch your files**. It updates your hidden `origin/main` pointer.
```bash
git fetch origin
```
*   *Use case:* "I wonder what my team has been doing?" (Safe, non-destructive).

### Pull
Basically `fetch` + `merge`. It downloads data AND tries to merge it into your current files.
```bash
git pull origin main
```
*   *Use case:* "Give me the latest updates right now."

## 5. Cloning
Starting from scratch? Download an entire repository.
```bash
git clone https://github.com/username/awesome-project.git
```
This automatically sets up the `origin` remote for you.

---
## 🧠 Exercises

### Exercise 1: Local Remote Simulation
Since you might not have GitHub set up yet, let's simulate remotes locally:

1.  **Create a "remote" repository:**
    ```bash
    # Go up one directory and create a bare repository (acts like GitHub)
    cd ..
    mkdir remote-repo.git
    cd remote-repo.git
    git init --bare
    cd ../my_app
    ```

2.  **Add it as remote:**
    ```bash
    git remote add origin ../remote-repo.git
    git remote -v
    ```

3.  **Push to it:**
    ```bash
    git push -u origin main
    ```

4.  **Verify:**
    ```bash
    git log --oneline
    ```

### Exercise 2: Clone and Modify
Simulate being a second developer:

1.  **Clone the "remote":**
    ```bash
    cd ..
    git clone remote-repo.git developer2-copy
    cd developer2-copy
    ```

2.  **Make changes:**
    ```bash
    echo "Developer 2 was here" > dev2.txt
    git add dev2.txt
    git commit -m "Add dev2 contribution"
    ```

3.  **Push changes:**
    ```bash
    git push origin main
    ```

4.  **Go back to original and pull:**
    ```bash
    cd ../my_app
    git pull origin main
    ls  # You should see dev2.txt!
    ```

### Exercise 3: Understanding Fetch vs Pull
1.  **In developer2-copy, make another change:**
    ```bash
    cd ../developer2-copy
    echo "More changes" >> dev2.txt
    git commit -am "Update dev2 file"
    git push
    ```

2.  **In my_app, fetch (don't merge yet):**
    ```bash
    cd ../my_app
    git fetch origin
    ```

3.  **Check status:**
    ```bash
    git status
    # Says "Your branch is behind 'origin/main'"
    ```

4.  **See what's coming:**
    ```bash
    git log origin/main
    # Shows the commit you haven't merged yet
    ```

5.  **Now merge:**
    ```bash
    git merge origin/main
    # Or simply: git pull
    ```

### Exercise 4: Tracking Branches
Understanding upstream relationships:

1.  **Create a new branch:**
    ```bash
    git switch -c feature-xyz
    echo "Feature XYZ" > xyz.txt
    git add xyz.txt && git commit -m "Add feature XYZ"
    ```

2.  **Push with upstream:**
    ```bash
    git push -u origin feature-xyz
    # The -u sets origin/feature-xyz as upstream
    ```

3.  **Make another commit:**
    ```bash
    echo "More XYZ work" >> xyz.txt
    git commit -am "Continue feature XYZ"
    ```

4.  **Now you can just:**
    ```bash
    git push  # No need to specify origin feature-xyz!
    ```

5.  **Check tracking:**
    ```bash
    git branch -vv
    # Shows which remote branches track which local branches
    ```

### Exercise 5: Handling Push Rejection
Simulate the common "rejected push" scenario:

1.  **In developer2-copy:**
    ```bash
    cd ../developer2-copy
    echo "Conflict incoming" > shared.txt
    git add shared.txt && git commit -m "Add shared file"
    git push
    ```

2.  **In my_app (DON'T pull yet):**
    ```bash
    cd ../my_app
    git switch main
    echo "Different content" > shared.txt
    git add shared.txt && git commit -m "Add shared file differently"
    ```

3.  **Try to push:**
    ```bash
    git push
    # REJECTED! Remote has changes you don't have
    ```

4.  **Fix it:**
    ```bash
    git pull  # This will create a merge conflict
    # Resolve the conflict in shared.txt
    git add shared.txt
    git commit -m "Resolve shared.txt conflict"
    git push  # Now it works!
    ```

### Exercise 6: Working with Multiple Remotes
Advanced: Setting up upstream and origin (fork workflow):

1.  **Add a second remote:**
    ```bash
    cd ../my_app
    # Create another "remote" repository
    cd ..
    mkdir upstream-repo.git
    cd upstream-repo.git
    git init --bare
    cd ../my_app

    # Add it as upstream
    git remote add upstream ../upstream-repo.git
    ```

2.  **View all remotes:**
    ```bash
    git remote -v
    # origin    ../remote-repo.git (fetch)
    # origin    ../remote-repo.git (push)
    # upstream  ../upstream-repo.git (fetch)
    # upstream  ../upstream-repo.git (push)
    ```

3.  **Fetch from upstream:**
    ```bash
    git fetch upstream
    ```

4.  **Rename a remote:**
    ```bash
    git remote rename upstream backup
    git remote -v
    ```

5.  **Remove a remote:**
    ```bash
    git remote remove backup
    git remote -v
    ```

### Challenge Exercise: Simulate Team Workflow
Practice a realistic collaborative scenario:

1.  You have 2 "developers" (my_app and developer2-copy)
2.  Both start from the same point
3.  Developer 1 (my_app) creates a feature branch, adds commits, pushes
4.  Developer 2 (developer2-copy) pulls the changes, reviews them
5.  Developer 2 makes their own feature branch, pushes
6.  Both merge their features to main

---

## 🎓 Checkpoint
Before moving to Module 4, make sure you can:
- [ ] Explain the difference between `fetch`, `pull`, and `push`
- [ ] Add and manage remote repositories
- [ ] Clone an existing repository
- [ ] Understand what `origin/main` means vs `main`
- [ ] Set up tracking branches with `-u`
- [ ] Resolve push rejections by pulling first

**Common Mistakes to Avoid:**
- Forgetting to pull before pushing (causes rejections)
- Not understanding that `origin/main` is a snapshot, not live
- Confusing `fetch` with `pull`

**Ready for GitHub?** See [Module 9: GitHub Workflow](09_github_workflow.md) for real remote workflows.

**Next:** [Module 4: Undoing & Resetting](04_undoing.md)
