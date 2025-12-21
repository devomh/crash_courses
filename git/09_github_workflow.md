# Module 9: GitHub Workflow Guide

## 🎯 The Goal
Learn the complete workflow for collaborating on GitHub, from creating your first repository to submitting pull requests on open-source projects.

---

## 1. GitHub Account Setup

### Create Account
1. Go to [github.com](https://github.com)
2. Click "Sign up"
3. Choose a professional username (you'll use this for your portfolio!)
4. Use your school/professional email
5. Verify your email address

### Profile Setup
1. Click your profile picture → Settings
2. **Public Profile:**
   - Add a profile picture
   - Add your name
   - Write a short bio
   - Add location (optional)
   - Add personal website (if you have one)

### Student Benefits (Optional)
If you're a student, get free GitHub Pro:
1. Go to [education.github.com](https://education.github.com)
2. Apply with your `.edu` email
3. Benefits include:
   - Unlimited private repositories
   - GitHub Copilot access
   - Free domain name

---

## 2. SSH Setup

### Why SSH?
- More secure than passwords
- No need to enter credentials every push
- Required by many organizations

### Setup Steps
Already covered in [Module 0](00_setup.md), but here's the quick version:

1. **Generate key:**
```bash
ssh-keygen -t ed25519 -C "your.email@example.com"
```

2. **Copy public key:**
```bash
# macOS/Linux
cat ~/.ssh/id_ed25519.pub

# Windows
type %USERPROFILE%\.ssh\id_ed25519.pub
```

3. **Add to GitHub:**
   - GitHub → Settings → SSH and GPG keys
   - Click "New SSH key"
   - Title: "My Laptop" (or whatever makes sense)
   - Paste the key
   - Click "Add SSH key"

4. **Test connection:**
```bash
ssh -T git@github.com
```
You should see: `Hi username! You've successfully authenticated...`

---

## 3. Creating Your First Repository

### Option A: Start on GitHub (Recommended for Beginners)

1. **On GitHub:**
   - Click the "+" icon → "New repository"
   - **Repository name:** `my-first-project` (lowercase, use hyphens)
   - **Description:** "Learning Git and GitHub"
   - **Visibility:** Public (or Private with GitHub Student Pack)
   - **Initialize with:**
     - ✅ Add a README file
     - ✅ Add .gitignore (choose template: Python, Node, Java, etc.)
     - ✅ Choose a license (MIT is common for learning projects)
   - Click "Create repository"

2. **On Your Computer:**
```bash
# Clone the repository
git clone git@github.com:username/my-first-project.git

# Navigate into it
cd my-first-project

# Start working!
```

### Option B: Start Locally

1. **On Your Computer:**
```bash
# Create and initialize project
mkdir my-first-project
cd my-first-project
git init
git branch -M main

# Create README
echo "# My First Project" > README.md
git add README.md
git commit -m "Initial commit"
```

2. **On GitHub:**
   - Click "+" → "New repository"
   - **Name:** `my-first-project`
   - **DO NOT** initialize with README (you already have one)
   - Click "Create repository"

3. **Connect Local to GitHub:**
```bash
git remote add origin git@github.com:username/my-first-project.git
git push -u origin main
```

---

## 4. Basic Workflow

### Daily Development Cycle

```bash
# 1. Start of day: Get latest changes
git pull origin main

# 2. Make changes to files
# ... edit code ...

# 3. See what changed
git status
git diff

# 4. Stage changes
git add filename.py           # Specific file
git add .                     # All files

# 5. Commit with meaningful message
git commit -m "Add user login feature"

# 6. Push to GitHub
git push origin main
```

### Working on a Feature

```bash
# Create feature branch
git checkout -b feature-user-profile

# Make changes, commit
git add .
git commit -m "Add user profile page"

# Push feature branch
git push -u origin feature-user-profile

# Switch back to main when done
git checkout main
```

---

## 5. Pull Requests (PRs)

### What is a Pull Request?
A request to merge your changes into another branch. It's called "Pull Request" because you're asking the maintainer to "pull" your changes.

### Creating a PR (Your Own Repository)

1. **Push your feature branch:**
```bash
git push -u origin feature-name
```

2. **On GitHub:**
   - You'll see a yellow banner: "Compare & pull request"
   - Or: Go to "Pull requests" tab → "New pull request"

3. **Fill out PR form:**
   - **Title:** Clear, descriptive (e.g., "Add user authentication")
   - **Description:**
     ```markdown
     ## What changed
     - Added login form
     - Created user session management
     - Added password hashing with bcrypt

     ## Why
     Users need to authenticate to access their profiles

     ## Testing
     - [ ] Tested login with valid credentials
     - [ ] Tested login with invalid credentials
     - [ ] Verified session persistence
     ```

4. **Create Pull Request**

5. **After Review:**
   - Click "Merge pull request"
   - Delete branch (GitHub will prompt you)

### Local Cleanup After Merge
```bash
# Switch to main
git checkout main

# Pull the merged changes
git pull origin main

# Delete local feature branch
git branch -d feature-name
```

---

## 6. Forking Workflow (Contributing to Open Source)

### Scenario: Contributing to someone else's project

1. **Fork the Repository:**
   - Go to the repository (e.g., `original-owner/awesome-project`)
   - Click "Fork" button (top right)
   - This creates `your-username/awesome-project`

2. **Clone YOUR Fork:**
```bash
git clone git@github.com:your-username/awesome-project.git
cd awesome-project
```

3. **Add Upstream Remote:**
```bash
# 'origin' = your fork
# 'upstream' = original repository
git remote add upstream git@github.com:original-owner/awesome-project.git

# Verify
git remote -v
```

4. **Create Feature Branch:**
```bash
# Get latest from original repo
git fetch upstream
git checkout -b fix-typo upstream/main
```

5. **Make Changes & Commit:**
```bash
# Fix the typo
git add .
git commit -m "Fix typo in README"
```

6. **Push to YOUR Fork:**
```bash
git push -u origin fix-typo
```

7. **Create Pull Request:**
   - Go to YOUR fork on GitHub
   - Click "Compare & pull request"
   - **Base repository:** `original-owner/awesome-project` base: `main`
   - **Head repository:** `your-username/awesome-project` compare: `fix-typo`
   - Fill out description professionally
   - Click "Create pull request"

8. **Wait for Review**
   - Maintainers may request changes
   - Make changes locally, commit, push to same branch
   - PR updates automatically!

### Keeping Your Fork Updated
```bash
# Get latest from original repo
git fetch upstream

# Merge into your main
git checkout main
git merge upstream/main

# Push to your fork
git push origin main
```

---

## 7. Code Review

### Reviewing a Pull Request

1. **Go to PR** on GitHub
2. **Files changed** tab shows all modifications
3. **Add comments:**
   - Click the "+" next to any line
   - Write comment
   - "Add single comment" or "Start a review"

4. **Submit Review:**
   - "Comment" - just feedback
   - "Approve" - looks good!
   - "Request changes" - needs fixes

### Good Review Practices
- Be specific: "Consider using `const` instead of `let` on line 42"
- Be kind: "Great work! One small suggestion..."
- Suggest, don't demand: "Have you considered...?" vs "Do this"
- Praise good code: "Nice solution to this edge case!"

---

## 8. Issues & Project Management

### Creating an Issue
Issues are for bug reports, feature requests, and discussions.

1. **Go to repository** → "Issues" tab
2. **New issue**
3. **Title:** Clear and specific
4. **Description:**
```markdown
## Description
The login button doesn't work on mobile Safari

## Steps to Reproduce
1. Open app on iPhone Safari
2. Navigate to login page
3. Click login button
4. Nothing happens

## Expected Behavior
Should navigate to dashboard

## Environment
- Device: iPhone 12
- OS: iOS 16
- Browser: Safari
```

### Labels
Add labels to categorize:
- `bug` - something broken
- `enhancement` - new feature
- `documentation` - docs needed
- `good first issue` - easy for beginners

### Linking Issues to PRs
In PR description:
```markdown
Fixes #42
Closes #13
```
When PR is merged, those issues auto-close!

---

## 9. GitHub Features for Students

### README.md
Your repository's front page. Make it shine:

```markdown
# Project Name

Brief description of what this does

## Installation
\`\`\`bash
npm install
\`\`\`

## Usage
\`\`\`bash
npm start
\`\`\`

## Features
- Feature 1
- Feature 2

## Contributing
Pull requests are welcome!

## License
MIT
```

### GitHub Pages (Free Website Hosting)
1. Repository → Settings → Pages
2. Source: Deploy from branch `main`
3. Folder: `/docs` or `/ (root)`
4. Your site: `https://username.github.io/repository-name`

### GitHub Actions (CI/CD)
Automate testing:
```yaml
# .github/workflows/test.yml
name: Tests
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Run tests
        run: npm test
```

---

## 10. Best Practices

### Repository Organization
```
my-project/
├── .gitignore
├── README.md
├── LICENSE
├── src/
│   └── main.py
├── tests/
│   └── test_main.py
└── docs/
    └── setup.md
```

### Commit Message Guidelines
```bash
# Good
git commit -m "Add input validation to login form"
git commit -m "Fix crash when username is empty"
git commit -m "Update README with installation steps"

# Bad
git commit -m "fixed stuff"
git commit -m "asdf"
git commit -m "final version"
```

### Branch Naming
```bash
# Good
feature/user-authentication
fix/login-button-crash
docs/update-readme
refactor/database-queries

# Bad
branch1
test
my-branch
```

---

## 🧠 Final Project: Your Portfolio Repository

Create a portfolio repository to showcase your work:

1. **Create repository:** `username/username`
   - This creates a special README that appears on your profile!

2. **Add a profile README:**
```markdown
# Hi, I'm [Your Name] 👋

## About Me
- 🎓 Computer Science student at [University]
- 🌱 Currently learning Web Development
- 💼 Looking for internships in Software Engineering

## Skills
- Languages: Python, JavaScript, Java
- Tools: Git, VS Code, Linux

## Projects
- [Project 1](link) - Description
- [Project 2](link) - Description

## Contact
- LinkedIn: [profile-link]
- Email: your.email@example.com
```

3. **Make it yours:**
   - Add badges (shields.io)
   - Include GitHub stats
   - Showcase your best repositories

---

## Quick Reference: GitHub CLI Commands

```bash
# Repository
gh repo create                    # Create new repo
gh repo clone owner/repo          # Clone repo
gh repo view                      # View in browser

# Pull Requests
gh pr create                      # Create PR
gh pr list                        # List PRs
gh pr view 42                     # View PR #42
gh pr checkout 42                 # Checkout PR locally
gh pr merge 42                    # Merge PR

# Issues
gh issue create                   # Create issue
gh issue list                     # List issues
gh issue close 42                 # Close issue
```

Install: [cli.github.com](https://cli.github.com)

---

## Congratulations!

You now know how to:
- ✅ Create and manage repositories
- ✅ Work with branches and PRs
- ✅ Contribute to open source
- ✅ Review code professionally
- ✅ Build your GitHub portfolio

**Your GitHub profile is your technical resume. Keep it active!**

---

**Return to:** [Course Structure](README.md) | [Troubleshooting](08_troubleshooting.md)
