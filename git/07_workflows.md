# Module 7: Collaboration Workflows

## 🎯 The Goal
Write code that others can read, review, and safely merge. Understand the social rituals of software development.

## 1. The Pull Request (PR) Model
GitHub/GitLab adds a layer *on top* of Git called "Pull Requests" (or Merge Requests).

### The "Feature Branch" Workflow
1.  **Clone** the repo.
2.  **Create** a branch (`feature-login`).
3.  **Commit** changes.
4.  **Push** the branch to `origin`.
5.  **Open a PR** on the website: "I have finished `feature-login`. Please merge it into `main`."
6.  **Review & Discuss:** Teammates comment on your code.
7.  **Merge:** Once approved, the maintainer clicks "Merge".

## 2. Forking Workflow (Open Source)
You don't have permission to push to the official `react` repo. How do you contribute?

1.  **Fork:** Click "Fork" on GitHub. This copies the repo to *your* account.
2.  **Clone:** Clone *your* fork (`origin`).
3.  **Upstream:** Add the *original* repo as a second remote (`upstream`).
    ```bash
    git remote add upstream https://github.com/facebook/react.git
    ```
4.  **Sync:** Pull from `upstream` to stay current, Push to `origin` to save work.
5.  **PR:** Open a PR from *your* fork to the *original* repo.

## 3. Writing Good Commit Messages
Your commit history is a story for the next developer (or future you).

**Bad:**
*   `fix`
*   `wip`
*   `stuff`

**Good:**
*   `Fix login timeout bug on Safari`
*   `Add user profile page with avatar upload`
*   `Refactor database connection logic`

**Structure:**
```text
Short summary (50 chars or less)

More detailed explanatory text, if necessary. Wrap it to about 72
characters.

- Bullet points are okay, too
- Use a hanging indent
```

## 4. Productivity: Aliases
Git commands are long. Make them short.

Open your `~/.gitconfig` file or run these commands:

```bash
# s instead of status
git config --global alias.s status

# co instead of checkout
git config --global alias.co checkout

# br instead of branch
git config --global alias.br branch

# Visual log (The "Dog" log: Decorate, Oneline, Graph)
git config --global alias.lg "log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit"
```

Now you can just type `git lg` to see a beautiful history graph!

---
## 🧠 Final Exercise
1.  Configure the `git lg` alias above.
2.  Run `git lg` on your repository.
3.  Simulate a "Code Review":
    *   Create a branch `bad-code`.
    *   Write some terrible code (e.g., `print("DEBUGGING HERE!!!")`).
    *   Commit it.
    *   Switch to `main`.
    *   Merge `bad-code`.
    *   Realize your mistake.
    *   Use `git revert` to undo it.
