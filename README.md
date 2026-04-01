# 🚀 zoom — Zero-Dependency Git Diff Tool

**zoom** is a fast, interactive, zero-dependency CLI tool to explore and export git diffs.

No fzf. No bat. No setup. Just pure bash + git.

---

## ✨ Features

* 🔀 PR-style diffs (branch vs base)
* ⏱ Last N commits diff
* 📁 Folder-specific filtering
* 🎯 Interactive mode (no need to remember commands)
* 🎨 Colored preview (native git)
* 📦 Save diffs to file
* 🧠 Smart naming (prefix + timestamp)
* ⚡ Works on any machine

---

## 📦 Installation

```bash
git clone https://github.com/<your-username>/zoom.git
cd zoom
chmod +x install.sh
./install.sh
```

---

## 🚀 Usage

### Interactive mode

```bash
zoom
```

### PR diff

```bash
zoom . main
```

### Last 5 commits

```bash
zoom . 5
```

### Staged changes

```bash
zoom --staged
```

---

## 🎯 Output

Diffs are saved to:

```bash
~/git_dumps/
```

---

## 🧠 Philosophy

* Zero dependencies
* Fast workflows
* Developer-first UX
* Works everywhere (servers, containers, local)

---

## 🔥 Why zoom?

Because typing this sucks:

```bash
git diff branchA..branchB -- path | less
```

And this doesn’t:

```bash
zoom
```

---
