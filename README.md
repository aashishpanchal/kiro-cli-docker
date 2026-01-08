# Kiro CLI Docker

Run [Kiro CLI](https://kiro.dev) in a containerized environment with persistent session data and workspace mounting.

## Features

- **Persistent Session**: Login data is saved and persists across container restarts
- **Workspace Integration**: Current directory is automatically mounted to `/workspace`
- **Developer Access**: Your `~/Developer` folder is accessible at `/workspace/joker`
- **Auto-build**: Script automatically builds the image if it doesn't exist
- **Lightweight**: Based on Alpine Linux 3.23
- **Interactive Shell**: Access container bash shell for debugging

## Quick Start

### Build the Image

```bash
./kiro.sh build
```

### Run Kiro CLI

```bash
# Login (first time)
./kiro.sh login

# Start chat
./kiro.sh chat

# Use any kiro-cli command
./kiro.sh agent
./kiro.sh --help
```

### Access Shell

```bash
./kiro.sh shell
```

## Installation (Optional Alias)

Add to your `~/.zshrc` or `~/.bashrc`:

```bash
alias kiro='~/Developer/docker/kiro-cli/kiro.sh'
```

Then reload:

```bash
source ~/.zshrc  # or source ~/.bashrc
```

Now use it anywhere:

```bash
kiro login
kiro chat
kiro shell
```

## Usage

### Basic Commands

```bash
./kiro.sh build              # Build Docker image
./kiro.sh login              # Login to Kiro CLI
./kiro.sh chat               # Start chat
./kiro.sh agent              # Manage agents
./kiro.sh shell              # Open bash shell
./kiro.sh [any-kiro-command] # Run any kiro-cli command
```

### Working with Files

```bash
# Navigate to your project
cd ~/Documents/myproject

# Run kiro-cli (current directory mounted to /workspace)
kiro chat

# Inside container, your files are at /workspace
```

## Container Structure

```
/workspace/              # Your current directory (dynamically mounted)
├── (your project files)
└── joker/              # Your ~/Developer folder

/root/.local/share/kiro-cli/  # Session data (persistent)
```

## Volume Mounts

The script automatically mounts:

1. **Session Data**: `./kiro-cli` → `/root/.local/share/kiro-cli`

   - Keeps your login session persistent

2. **Developer Folder**: `~/Developer` → `/workspace/joker`

   - Access all your development projects

3. **Current Directory**: `$(pwd)` → `/workspace`
   - Work with files in your current location

## Directory Structure

```
kiro-cli/
├── Dockerfile          # Docker image definition
├── kiro.sh            # Main wrapper script
├── kiro-cli/          # Persistent session data
└── README.md          # This file
```

## Examples

### Example 1: Use in Any Project

```bash
cd ~/projects/my-website
kiro chat
# Kiro CLI can now access files in my-website
```

### Example 2: Access Developer Folder

```bash
cd ~/Documents
kiro shell

# Inside container:
ls /workspace/joker/docker/kiro-cli
cd /workspace/joker/python/myapp
```

### Example 3: Persistent Login

```bash
# First time
kiro login
# Enter credentials

# Later (even after container restart)
kiro chat
# Already logged in!
```

## Troubleshooting

### Image not found

The script auto-builds, but you can manually build:

```bash
./kiro.sh build
```

### Session data lost

Make sure `./kiro-cli/` directory exists and contains `data.sqlite3`

### Permission issues

The container runs as root user for maximum compatibility

### Empty joker folder created

The script automatically cleans up empty Docker mount artifacts after exit

## Technical Details

- **Base Image**: Alpine Linux 3.23
- **Kiro CLI Version**: 1.23.1 (auto-installed)
- **User**: root
- **Working Directory**: /workspace
- **Resource Limits**: Configurable in script

## Requirements

- Docker installed and running
- Bash shell
- Internet connection (for first-time build)

## Author

Built with ❤️ for easier Kiro CLI usage
