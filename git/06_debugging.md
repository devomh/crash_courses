# Module 6: Debugging & Tools

## 🎯 The Goal
Find bugs faster than a human ever could and learn how to document releases properly.

## 1. Git Bisect: The Bug Hunter
### Scenario: The Mysterious Regression
The app worked yesterday. It's broken today. There are 50 commits between then and now. Which one broke it?

Instead of checking all 50, use binary search.

1.  **Start:** `git bisect start`
2.  **Mark current as bad:** `git bisect bad`
3.  **Find a known good commit:** `git bisect good <old-hash>`
4.  **Git switches you** to the middle commit. You test the app.
5.  **Tell Git:** `git bisect good` (if it works) or `git bisect bad` (if it's broken).
6.  **Repeat** until Git points to the exact commit that introduced the bug.
7.  **Exit:** `git bisect reset`.

## 2. Git Blame: "Who did this?"
Find out who changed each line of a file and why (via the commit message).

```bash
git blame important_file.py
```
*   *Tip:* In VS Code, the "GitLens" extension does this automatically in the UI.

## 3. Tagging: Milestone Marking
Commits hashes are hard to remember. Tags are human-readable aliases for specific commits (usually releases).

### Lightweight Tag
```bash
git tag v1.0.0
```

### Annotated Tag (Recommended for releases)
Includes the creator, date, and a message.
```bash
git tag -a v1.1.0 -m "Stable release with new UI"
```

## 4. Ignoring Files (.gitignore)
Don't track node_modules, log files, or `.env` secrets.

Create a `.gitignore` file in the root:
```text
# Ignore OS files
.DS_Store
Thumbs.db

# Ignore build folders
dist/
build/

# Ignore secrets
.env
*.pem
```

---
## 🧠 Exercise
1.  Create a `.gitignore` file and add `*.log`.
2.  Create `test.log`. Run `git status`. (It should be ignored).
3.  Create an annotated tag `v0.1-alpha` on your current commit.
4.  Run `git tag` to list them.
5.  Run `git show v0.1-alpha` to see the tag details.
