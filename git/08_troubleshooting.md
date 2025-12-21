# Module 8: Troubleshooting & FAQ

## 🎯 The Goal
Get unstuck quickly when Git throws errors or behaves unexpectedly. This is your troubleshooting reference guide.

---

## Common Error Messages

### 1. "fatal: not a git repository"
**Error:**
```
fatal: not a git repository (or any of the parent directories): .git
```

**Cause:** You're trying to run Git commands outside a Git repository.

**Solution:**
```bash
# Check if you're in the right directory
pwd

# Initialize a new repository if needed
git init

# Or navigate to your repository
cd /path/to/your/project
```

---

### 2. "Your branch is ahead of 'origin/main' by X commits"
**What it means:** You have local commits that haven't been pushed to the remote.

**Solution:**
```bash
# Push your commits
git push origin main

# If the remote has been updated, pull first
git pull origin main
git push origin main
```

---

### 3. "merge conflict"
**Error:**
```
CONFLICT (content): Merge conflict in file.txt
Automatic merge failed; fix conflicts and then commit the result.
```

**Cause:** Two branches modified the same lines of code.

**Solution:**
1. Open the conflicted file. Look for conflict markers:
```text
<<<<<<< HEAD
Your changes
=======
Their changes
>>>>>>> branch-name
```

2. Edit the file to resolve conflicts (keep what you want, remove markers)
3. Stage and commit:
```bash
git add file.txt
git commit -m "Resolve merge conflict"
```

**Quick tip:** Use VS Code's built-in merge conflict resolver (click "Accept Current Change" or "Accept Incoming Change").

---

### 4. "Permission denied (publickey)"
**Error:**
```
git@github.com: Permission denied (publickey).
fatal: Could not read from remote repository.
```

**Cause:** SSH authentication not set up properly.

**Solution:**
```bash
# Check if you have SSH keys
ls -al ~/.ssh

# Generate new SSH key if needed
ssh-keygen -t ed25519 -C "your.email@example.com"

# Add to ssh-agent
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519

# Copy public key and add to GitHub
cat ~/.ssh/id_ed25519.pub
```

Then add the key to GitHub: Settings → SSH and GPG keys → New SSH key

**Alternative:** Use HTTPS instead of SSH:
```bash
git remote set-url origin https://github.com/username/repo.git
```

---

### 5. "You have divergent branches"
**Error:**
```
hint: You have divergent branches and need to specify how to reconcile them.
```

**Cause:** Local and remote branches have different commits.

**Solution:**
```bash
# Option 1: Merge (creates merge commit)
git pull --no-rebase

# Option 2: Rebase (cleaner history)
git pull --rebase

# Set default behavior
git config pull.rebase false  # merge (default)
git config pull.rebase true   # rebase
```

---

### 6. "Detached HEAD state"
**Error:**
```
You are in 'detached HEAD' state...
```

**What it means:** You're not on any branch, just viewing a specific commit.

**Solution:**
```bash
# To just look around, do nothing. When done:
git checkout main

# To save work from detached HEAD:
git checkout -b new-branch-name  # Creates branch from current position
```

---

### 7. "failed to push some refs"
**Error:**
```
! [rejected]        main -> main (fetch first)
error: failed to push some refs to 'origin'
```

**Cause:** Remote has commits you don't have locally.

**Solution:**
```bash
# Pull first, then push
git pull origin main
git push origin main

# If you're SURE you want to overwrite remote (dangerous!)
git push --force origin main  # ⚠️ Use with extreme caution
```

---

### 8. "Please commit your changes or stash them"
**Error:**
```
error: Your local changes to the following files would be overwritten by checkout
Please commit your changes or stash them before you switch branches.
```

**Cause:** You have uncommitted changes that would be lost.

**Solution:**
```bash
# Option 1: Commit changes
git add .
git commit -m "Work in progress"

# Option 2: Stash changes
git stash
# ... switch branches ...
git stash pop  # when you come back
```

---

## Common Scenarios

### Undo Last Commit (Not Pushed)
```bash
# Keep changes, undo commit
git reset --soft HEAD~1

# Discard changes completely
git reset --hard HEAD~1
```

### Undo Last Commit (Already Pushed)
```bash
# Safe way - creates new commit
git revert HEAD
git push
```

### Remove File from Staging
```bash
git reset HEAD filename.txt
```

### Discard All Local Changes
```bash
# ⚠️ This is destructive!
git reset --hard HEAD
git clean -fd  # removes untracked files
```

### See What Changed
```bash
# See unstaged changes
git diff

# See staged changes
git diff --staged

# See changes in a specific commit
git show <commit-hash>
```

### Change Last Commit Message
```bash
# If not pushed yet
git commit --amend -m "New message"

# If already pushed (avoid if others pulled your branch)
git commit --amend -m "New message"
git push --force
```

### Recover Deleted Branch
```bash
# Find the commit where branch was
git reflog

# Recreate branch
git checkout -b branch-name <commit-hash>
```

### Clone Takes Forever
```bash
# Shallow clone (faster, less history)
git clone --depth 1 https://github.com/user/repo.git
```

---

## Preventive Best Practices

### 1. Commit Often
- Small, frequent commits are easier to manage than giant ones
- Commit complete, working changes

### 2. Pull Before Push
```bash
# Good habit
git pull
git push
```

### 3. Use Branches for Features
```bash
# Don't work directly on main
git checkout -b feature-xyz
```

### 4. Check Status Before Committing
```bash
git status  # Run this frequently!
```

### 5. Write Meaningful Commit Messages
```bash
# Bad
git commit -m "fix"

# Good
git commit -m "Fix login timeout on Safari browsers"
```

### 6. Don't Commit Sensitive Data
```bash
# Add to .gitignore BEFORE committing
.env
*.pem
config/secrets.yml
```

If you accidentally committed secrets:
```bash
# Remove from history (complex, seek help)
git filter-branch --force --index-filter \
  "git rm --cached --ignore-unmatch .env" \
  --prune-empty --tag-name-filter cat -- --all
```
Then **rotate/change the exposed credentials immediately!**

---

## Quick Reference: Command Cheat Sheet

### Status & Information
```bash
git status              # Current state
git log                 # Commit history
git log --oneline       # Compact history
git diff                # Unstaged changes
git diff --staged       # Staged changes
```

### Basic Workflow
```bash
git add <file>          # Stage file
git add .               # Stage all
git commit -m "msg"     # Commit staged
git push                # Upload to remote
git pull                # Download from remote
```

### Branching
```bash
git branch              # List branches
git branch <name>       # Create branch
git checkout <name>     # Switch branch
git checkout -b <name>  # Create and switch
git merge <branch>      # Merge branch into current
git branch -d <name>    # Delete branch
```

### Undoing
```bash
git reset HEAD <file>   # Unstage file
git checkout -- <file>  # Discard changes
git reset --soft HEAD~1 # Undo last commit, keep changes
git reset --hard HEAD~1 # Undo last commit, discard changes
git revert <commit>     # Create commit that undoes another
```

### Stashing
```bash
git stash               # Save current work
git stash list          # List stashes
git stash pop           # Apply and remove stash
git stash apply         # Apply but keep stash
```

### Remote
```bash
git remote -v           # List remotes
git remote add <name> <url>  # Add remote
git fetch               # Download (no merge)
git pull                # Download and merge
git push                # Upload
```

---

## When to Ask for Help

If you've tried the solutions above and still stuck:

1. **Copy the full error message** - don't paraphrase
2. **Check Git documentation**: `git help <command>`
3. **Search Stack Overflow** - someone has likely had your issue
4. **Ask your instructor/TA** with:
   - The command you ran
   - The full error message
   - What you were trying to do
   - What you've already tried

---

## 🧠 Remember
- **Git is forgiving** - Most "disasters" are recoverable with `git reflog`
- **When in doubt, commit first** - You can always undo commits, but you can't recover uncommitted work
- **`git status` is your friend** - Run it constantly
- **Read error messages carefully** - Git often tells you exactly what to do

**Next:** [Module 9: GitHub Workflow Guide](09_github_workflow.md) or return to [Course Structure](README.md)
