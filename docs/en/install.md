# Installation

[Türkçe](../tr/kurulum.md) | **English**

![How installation works](../img/install-en.png)

## Requirements

| System | Needs |
|---|---|
| Linux (x64, ARM64) | `bash`, `git`, `curl`, `tar`, `bzip2` |
| macOS (Intel, Apple) | `git` |
| Windows 10 and 11 | [Git for Windows](https://git-scm.com/download/win) |

You need about 300 MB of free space. The shield also needs Docker.

## Install

In your project folder:

```bash
git clone --depth 1 --branch v1.0.0 https://github.com/ewolwes/one-shot-security.git .oneshot
./.oneshot/install.sh
```

On Windows, double-click `.oneshot\install.cmd` instead of running the second line.

## Options

| Command | What it does |
|---|---|
| `./install.sh --no-hook` | Skips the git hook |
| `./install.sh /path/to/project` | Installs the hook for a project in another folder |
| `./install.sh --uninstall` | Removes the tools and the hook |

## What changes in your project

- A `.oneshot` folder is added. Git ignores it.
- A git hook is installed that stops commits containing secrets. An existing hook is left alone, and the line to add is printed.

## Troubleshooting

| Message | Fix |
|---|---|
| `SHA-256 tutmadi` (hash mismatch) | The file is damaged or altered. Try again, and [report it](../../SECURITY.md) if it continues |
| `indirilemedi` (download failed) | Check your internet or proxy settings |
| `gerekli ama kurulu degil` (required but missing) | Install the named program with your package manager |
