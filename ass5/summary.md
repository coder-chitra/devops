Let's start **Assignment 5: Git & GitHub**.

I'll teach you this practically, just like we did with Shell Scripting. We'll use your Ubuntu EC2 terminal (or your local VS Code terminal).

The assignment has two main parts:

1. Git and GitHub Basics Workflow
2. Branching, Merging and Diffs Workflow

**First, understand these two terms:**

- **Git:** A tool that tracks changes in your code.
- **GitHub:** An online platform where you store and share Git repositories.

[EP206: Git Workflow: Essential Commands](https://images.openai.com/static-rsc-4/40dtdarM72a0yrUwHB_bg9WUb_nVlkAhzaFgk9tfxpASoWxO5uBJkru3OucmIBp1UoVcSD__fRMg8i2xB9-kj_MbS4Cdc7O1BrmYVGtZEDcE-rNX8Q6K3KGajpSqgjO1u5qaI3yYJeimPIE54m3tglatl5q3MI0zByGrCDKYtpI?purpose=inline)

[blog.bytebytego.com](https://blog.bytebytego.com/p/ep206-git-workflow-essential-commands?utm_source=chatgpt.com)

The basic Git workflow is:

`Working Directory → Staging Area → Local Repository → GitHub`

# **Part 1: Git and GitHub Basics Workflow**

## **1A. Clone any public repository**

**Aim:** Download an existing public GitHub repository to your computer.

Syntax:

```
git clone REPOSITORY_URL
```

Example:

```
git clone https://github.com/octocat/Hello-World.git
```

Go inside the downloaded folder:

```
cd Hello-World
```

Check files:

```
ls
```

**Understanding:**

- `git clone` downloads a repository.
- `cd` enters the directory.
- `ls` displays files.

1A completed

## **1B. Create a public repository with README.md and commit changes**

**Step 1: Open GitHub**

[Create a new GitHub repository](https://github.com/new?utm_source=chatgpt.com)

Create a repository with these details:

- Repository name: `git-assignment`
- Visibility: Public
- Select: Add a README file
- Click: Create repository

**Step 2: Clone your repository**

Copy its HTTPS URL from GitHub.

```
git clone https://github.com/coder-chitra/git-assignment.git
```

Enter the folder:

```
cd git-assignment
```

**Step 3: Edit README.md**

```
nano README.md
```

Write:

```
# Git Assignment

This repository is created to learn Git and GitHub.

It demonstrates basic Git commands, commits, and branching.
```

Save using `Ctrl + O`, Enter, `Ctrl + X`.

**Step 4: Add and commit changes**

```
git add README.md
git commit -m "Updated README file"
```

**Understanding:**

| Command      | Purpose                 |
| ------------ | ----------------------- |
| `git add`    | Adds changes to staging |
| `git commit` | Saves changes locally   |
| `-m`         | Adds commit message     |

## **1C. Globally configure username and email**

**Aim:** Set your Git identity.

Run:

```
git config --global user.name "coder-chitra"
git config --global user.email "YOUR_GITHUB_EMAIL"
```

Check configuration:

```
git config --global --list
```

**Understanding:**

- `user.name` – Your Git username.
- `user.email` – Your Git email.
- `--global` – Applies configuration to all your local repositories.

## **1D. Pull README.md from the previously created repository**

**Aim:** Get the latest changes from GitHub.

```
git pull origin main
```

**Understanding:**

- `git pull` – Downloads and integrates remote changes.
- `origin` – Default name of the remote repository.
- `main` – Branch name.

## **1E. Edit README.md and create index.html**

Edit README:

```
nano README.md
```

Add another line:

```
Learning HTML and Git commands.
```

Create HTML file:

```
nano index.html
```

Add:

```

<!DOCTYPE html>
<html>
<head>
    <title>Git Assignment</title>
</head>
<body>
    <h1>Welcome to GitHub</h1>
    <p>My first Git assignment.</p>
</body>
</html>

```

Save both files.

Add both to staging:

```
git add README.md index.html
```

Check staging:

```
git status
```

## **1F. Push changes using upstream flag**

**Aim:** Upload your changes to GitHub.

```
git commit -m "Added index.html and updated README"
```

Now push:

```
git push --set-upstream origin main
```

Short form:

```
git push -u origin main
```

**Understanding:**

- `git push` – Uploads commits to GitHub.
- `-u` – Sets the upstream branch.
- `origin` – Remote repository.
- `main` – Branch being pushed.

Since you previously faced GitHub password authentication errors, use your Personal Access Token if Git asks for an HTTPS password.

Part 1 completed

# **Part 2: Branching, Merging and Diffs Workflow**

Now we'll understand branches.

**What is a branch?**

A branch is a separate line of development. It lets us work on new features without disturbing the main code.

[Git - Basic Branching and Merging](https://images.openai.com/static-rsc-4/FSnKygKGfMK03KnK33gDyLx2HjSFIFU40aiAvpVda-DXjNOZX9vx0uJTkUX52Vi7lyUqA7LbKacCJAoCy3fKiTeZ2Rm7oWfD7QXR4LHygVJbzh2mHFYtqsm8zIZK0_tSLi3-Q_Jg9A1j4QBm-o0y3YI2YqNwVk4ExyArqXAXiwU?purpose=inline)

[git-scm.com](https://git-scm.com/book/id/v2/Git-Branching-Basic-Branching-and-Merging?utm_source=chatgpt.com)

We'll use the same `git-assignment` repository.

First, make sure you're inside it:

```
cd git-assignment
```

## **2A. Create commits C0, C1 and C2 (Figure 0.1)**

We need three commits on the `main` branch.

**C0 – Add an h1 tag in README.md**

```
echo "# Branching Practice" >> README.md

git add README.md

git commit -m "C0: Added h1 tag in README"
```

**C1 – Create a new text file**

```
echo "This is version 1" > new.txt

git add new.txt

git commit -m "C1: Created new text file"
```

**C2 – Modify the text file**

```
echo "This is version 2" >> new.txt

git add new.txt

git commit -m "C2: Modified text file"
```

Check commits:

```
git log --oneline
```

Push to GitHub:

```
git push origin main
```

Figure 0.1 completed

## **2B. Create iss53 branch and commit C3 (Figure 0.2)**

**Aim:** Create a branch named `iss53`, update README.md and create index.html.

**Step 1: Create and switch to branch**

```
git switch -c iss53
```

**Step 2: Update README.md**

```
echo "Working on issue 53" >> README.md
```

**Step 3: Create index.html**

```
nano index.html
```

Add:

```
<h1>Issue 53 Page</h1>
```

**Step 4: Commit C3**

```
git add README.md index.html

git commit -m "C3: Added index.html and updated README"
```

**Step 5: Compare C1 and C2**

```
git diff main~1 main
```

This shows the difference between the previous commit (C1) and the current main commit (C2).

**Step 6: Compare main and iss53**

```
git diff main iss53
```

This displays changes between both branches.

**Step 7: Push iss53 branch to GitHub**

```
git push -u origin iss53
```

Figure 0.2 completed

## **2C. Create hotfix branch and commit C4 (Figure 0.3)**

**Aim:** Create a `hotfix` branch and update the existing `new.txt` file.

Important: Create hotfix from `main`, not from `iss53`.

**Step 1: Switch to main**

```
git switch main
```

**Step 2: Create hotfix branch**

```
git switch -c hotfix
```

**Step 3: Update new\.txt**

```
echo "Hotfix update" >> new.txt
```

**Step 4: Commit C4**

```
git add new.txt

git commit -m "C4: Updated new text file in hotfix"
```

**Step 5: Push hotfix branch**

```
git push -u origin hotfix
```

Figure 0.3 completed

## **2D. Merge hotfix into main and delete hotfix (Figure 0.4)**

**Aim:** Merge changes from hotfix into main.

**Step 1: Switch to main**

```
git switch main
```

**Step 2: Merge hotfix**

```
git merge hotfix
```

Now the changes made in hotfix are included in main.

**Step 3: Push updated main**

```
git push origin main
```

**Step 4: Delete hotfix branch locally**

```
git branch -d hotfix
```

**Step 5: Delete hotfix branch remotely**

```
git push origin --delete hotfix
```

Figure 0.4 completed

## **2E. Merge iss53 into main and delete iss53**

**Aim:** Merge the issue53 branch into main and delete it.

**Step 1: Switch to main**

```
git switch main
```

**Step 2: Merge iss53**

```
git merge iss53
```

**Step 3: Push updated main**

```
git push origin main
```

**Step 4: Delete local iss53 branch**

```
git branch -d iss53
```

**Step 5: Delete remote iss53 branch**

```
git push origin --delete iss53
```

Part 2 completed

# **Important Git commands – Quick revision**

| Command         | Purpose                        |
| --------------- | ------------------------------ |
| `git clone`     | Download repository            |
| `git init`      | Initialize repository          |
| `git config`    | Configure username/email       |
| `git add`       | Stage changes                  |
| `git commit`    | Save changes                   |
| `git push`      | Upload changes                 |
| `git pull`      | Download and integrate changes |
| `git status`    | Check repository status        |
| `git log`       | View commit history            |
| `git branch`    | List branches                  |
| `git switch`    | Switch branches                |
| `git switch -c` | Create and switch branch       |
| `git diff`      | Compare changes                |
| `git merge`     | Merge branches                 |
| `git branch -d` | Delete local branch            |

# **Assignment completion checklist**

**Your practical progress**

# **0/11**

1A – Clone public repository

1B – Create public repository and README

1C – Configure Git username and email

1D – Pull README from remote

1E – Edit README and create index.html

1F – Push using upstream flag

2A – Create C0, C1 and C2

2B – Create iss53 and C3, compare diffs

2C – Create hotfix and C4

2D – Merge hotfix into main and delete

2E – Merge iss53 into main and delete

**My suggestion:** Don't just copy-paste all commands. Execute them section by section and check GitHub after each push.

One important thing: For Part 2, if you encounter a merge conflict, don't randomly delete files or force-push. Show me the error and we'll resolve it.

You can start with **1A and 1B**. We'll get the complete assignment done without making Git unnecessarily complicated.
