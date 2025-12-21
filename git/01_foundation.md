# Module 1: The Foundation

## 🎯 The Goal
Stop renaming files like `final_v1.py`, `final_v2_really_final.py`, and `final_BROKEN.py`.

Think of Git as a "Save Game" system for your code. You can save your progress (commit), look back at your journey (log), and if you mess up, load a previous save.

## 1. The Three States
Git isn't just "saving files." It has three specific areas where your code lives. Understanding this is the key to not hating Git later.

```mermaid
flowchart LR
    WD[Working Directory] -- git add --> Index[Staging Area]
    Index -- git commit --> Repo[Repository]
    Repo -- git checkout --> WD
    
    style WD fill:#ff9999,stroke:#333,stroke-width:2px,color:black
    style Index fill:#ffff99,stroke:#333,stroke-width:2px,color:black
    style Repo fill:#99ff99,stroke:#333,stroke-width:2px,color:black
```

1.  **Working Directory:** The files you are currently editing.
2.  **Staging Area (Index):** The specific changes you have selected to be part of the *next* save.
3.  **Repository:** The database of all your "Saved Games" (commits).

## 2. Setting the Stage (Configuration)
Before playing, tell Git who you are. This information is baked into every snapshot you take.

```bash
git config --global user.name "Jane Doe"
git config --global user.email "jane@example.com"
```

## 3. Your First Repository
Let's pretend we are building a simple "Hello World" app.

### Scenario: The Beginning
You have a folder `my_app` and you want to start tracking it.

```bash
mkdir my_app
cd my_app
git init
```
*   `git init`: Creates a hidden `.git` folder. This *is* the repository.

### Step 1: Create a file
Create `hello.txt` with the text "Hello World".
```bash
echo "Hello World" > hello.txt
```

### Step 2: Check Status
ALWAYS check status. It tells you where your files are in the diagram above.
```bash
git status
```
*   *Output:* `Untracked files: hello.txt`. It's in the **Working Directory**, but Git ignores it.

### Step 3: Stage it
Move the change to the **Staging Area**.
```bash
git add hello.txt
```
*   *Tip:* Use `git add .` to stage everything (careful with this!).

### Step 4: Commit it
Take the snapshot. Move it to the **Repository**.
```bash
git commit -m "Initial commit: Add hello.txt"
```
*   `-m`: Stands for "message". Make it descriptive!

## 4. The History
See your save history.
```bash
git log
```
You will see a hash (like `e3f1a2...`). That is the unique ID of your commit.

---
## 🧠 Exercises

### Exercise 1: Your First Commit Journey
1.  Modify `hello.txt` to say "Hello Universe".
2.  Run `git status`. Notice it's "modified" but "not staged".
3.  Run `git add hello.txt`.
4.  Run `git status` again. See the difference?
5.  Run `git commit -m "Update greeting to be more inclusive"`.
6.  Run `git log`. You should see 2 commits now.

### Exercise 2: Multiple Files
1.  Create a second file: `echo "Git is powerful" > notes.txt`
2.  Create a third file: `echo "# My Project" > README.md`
3.  Run `git status`. Both should be "Untracked".
4.  Stage both: `git add notes.txt README.md` (or `git add .`)
5.  Commit: `git commit -m "Add project notes and README"`
6.  Verify with `git log --oneline` (shows compact history)

### Exercise 3: Understanding the Three States
Practice moving files between states:

1.  Modify `hello.txt`: `echo "Hello Git World" > hello.txt`
2.  Check: `git status` (Working Directory - modified)
3.  Stage it: `git add hello.txt`
4.  Check: `git status` (Staging Area - ready to commit)
5.  Modify it again BEFORE committing: `echo "Hello Amazing Git World" > hello.txt`
6.  Check: `git status` (Now you have staged AND unstaged changes!)
7.  See the difference: `git diff` (shows unstaged) vs `git diff --staged` (shows staged)
8.  Stage the new changes: `git add hello.txt`
9.  Commit: `git commit -m "Make greeting more enthusiastic"`

### Exercise 4: The .gitignore File
1.  Create a file you DON'T want to track: `echo "secret_password=12345" > .env`
2.  Run `git status`. It shows as untracked (bad for secrets!)
3.  Create `.gitignore`: `echo ".env" > .gitignore`
4.  Run `git status` again. `.env` is now ignored!
5.  Commit the .gitignore: `git add .gitignore && git commit -m "Add gitignore for environment files"`

### Challenge Exercise
Without looking at the answers, try to:
1.  Create a new file called `script.py`
2.  Add it to staging
3.  Realize you made a mistake and want to unstage it (Hint: `git status` tells you how!)
4.  Make changes to the file
5.  Stage and commit it properly

**Answer:** `git reset HEAD script.py` unstages the file.

---

## 🎓 Checkpoint
Before moving to Module 2, make sure you can:
- [ ] Explain the difference between Working Directory, Staging Area, and Repository
- [ ] Stage and commit files confidently
- [ ] View your commit history with `git log`
- [ ] Use `git status` to check your repository state
- [ ] Create and use a `.gitignore` file

**Next:** [Module 2: Branching & Merging](02_branching.md)
