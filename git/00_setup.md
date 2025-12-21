# Module 0: Setup & Installation

## 🎯 The Goal
Get Git installed and configured on your computer so you're ready to start version controlling your projects.

## 1. Installation

### Windows
**Option 1: Git for Windows (Recommended)**
1. Download from [git-scm.com/download/win](https://git-scm.com/download/win)
2. Run the installer
3. **Important settings during installation:**
   - Use "Git from the command line and also from 3rd-party software"
   - Use "Checkout Windows-style, commit Unix-style line endings"
   - Use MinTTY as the terminal emulator
   - Enable file system caching

**Option 2: GitHub Desktop**
- Download from [desktop.github.com](https://desktop.github.com)
- Includes Git CLI automatically

### macOS
**Option 1: Homebrew (Recommended)**
```bash
# Install Homebrew first if you don't have it
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Then install Git
brew install git
```

**Option 2: Xcode Command Line Tools**
```bash
xcode-select --install
```
Follow the prompts to install.

**Option 3: Download Installer**
- Download from [git-scm.com/download/mac](https://git-scm.com/download/mac)

### Linux

**Debian/Ubuntu:**
```bash
sudo apt update
sudo apt install git
```

**Fedora:**
```bash
sudo dnf install git
```

**Arch Linux:**
```bash
sudo pacman -S git
```

## 2. Verify Installation
After installing, open a terminal/command prompt and run:
```bash
git --version
```

You should see something like:
```
git version 2.40.0
```

## 3. Initial Configuration
Git needs to know who you are. This information appears in every commit you make.

### Set Your Identity
```bash
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

**Important:** Use the same email address you'll use for GitHub/GitLab.

### Set Default Branch Name
Modern Git uses `main` instead of `master`:
```bash
git config --global init.defaultBranch main
```

### Set Default Editor (Optional)
Choose your preferred text editor for commit messages:

**VS Code:**
```bash
git config --global core.editor "code --wait"
```

**Nano (beginner-friendly):**
```bash
git config --global core.editor "nano"
```

**Vim:**
```bash
git config --global core.editor "vim"
```

### Enable Helpful Color Coding
```bash
git config --global color.ui auto
```

## 4. Verify Configuration
Check your settings:
```bash
git config --list
```

You should see your name, email, and other settings.

## 5. Optional: GUI Tools

While this course focuses on the command line, these tools can help visualize Git:

### VS Code (Recommended for Beginners)
- **Built-in Git support:** Source Control tab in the sidebar
- **Extensions:** GitLens (highly recommended)

### GitHub Desktop
- Simple visual interface
- Great for beginners
- [desktop.github.com](https://desktop.github.com)

### GitKraken
- Powerful graph visualization
- [gitkraken.com](https://gitkraken.com)

### SourceTree
- Free, feature-rich
- [sourcetreeapp.com](https://sourcetreeapp.com)

## 6. SSH Setup (For GitHub/GitLab)
This is optional for now but highly recommended for working with remote repositories.

### Generate SSH Key
```bash
ssh-keygen -t ed25519 -C "your.email@example.com"
```

Press Enter to accept the default file location. You can set a passphrase or leave it empty.

### Add SSH Key to ssh-agent

**macOS/Linux:**
```bash
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
```

**Windows (Git Bash):**
```bash
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
```

### Copy Your Public Key

**macOS/Linux:**
```bash
cat ~/.ssh/id_ed25519.pub
```

**Windows:**
```bash
cat ~/.ssh/id_ed25519.pub
```

Copy the entire output. You'll add this to GitHub/GitLab in Module 9.

## 7. Quick Test
Let's make sure everything works:

```bash
# Create a test directory
mkdir git-test
cd git-test

# Initialize a Git repository
git init

# Create a test file
echo "Hello Git!" > test.txt

# Check status
git status

# Stage the file
git add test.txt

# Commit
git commit -m "My first commit"

# View history
git log
```

If all commands work without errors, you're ready!

## 8. Getting Help

### Built-in Documentation
```bash
# General help
git help

# Help for a specific command
git help add
git help commit
```

### Quick Command Reference
```bash
# Short version of help
git add -h
git commit -h
```

---

## 🧠 Checkpoint
Before moving to Module 1, make sure you can:
- [ ] Run `git --version` successfully
- [ ] Your name and email are configured (`git config --list`)
- [ ] You can create a test repository and make a commit
- [ ] You understand where to get help (`git help`)

**Next:** [Module 1: The Foundation](01_foundation.md)
