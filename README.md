# SpiderFoot Launcher Script

A simple bash service manager for [SpiderFoot](https://github.com/smicallef/spiderfoot), the open-source OSINT automation tool.

## What It Does

Manages SpiderFoot as a background service with start/stop/restart controls, PID tracking, and log management. Useful if you're running SpiderFoot natively (not via Docker) and want a clean way to manage it.

## Requirements

- SpiderFoot installed with Python virtual environment
- Bash shell
- curl (for status checks)

## Installation

1. Clone SpiderFoot and set up the virtual environment:
```bash
git clone https://github.com/smicallef/spiderfoot.git
cd spiderfoot
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

2. Download the launcher script:
```bash
curl -o spiderfoot.sh https://raw.githubusercontent.com/Ahkuu/spiderfoot-launcher/main/spiderfoot.sh
chmod +x spiderfoot.sh
```

3. (Optional) Add to PATH:
```bash
mkdir -p ~/bin
ln -s /path/to/spiderfoot/spiderfoot.sh ~/bin/spiderfoot
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

## Usage

```bash
./spiderfoot.sh start     # Start SpiderFoot web server
./spiderfoot.sh stop      # Stop SpiderFoot
./spiderfoot.sh restart   # Restart SpiderFoot
./spiderfoot.sh status    # Check if running and web UI responding
./spiderfoot.sh logs      # Tail the log file (Ctrl+C to exit)
./spiderfoot.sh modules   # List all available modules
```

## Configuration

Edit the variables at the top of the script to customize:

```bash
SPIDERFOOT_DIR="$HOME/spiderfoot"  # Installation directory
VENV="$SPIDERFOOT_DIR/venv"        # Virtual environment path
HOST="127.0.0.1"                   # Bind address
PORT="5001"                        # Web UI port
```

## Files Created

| File | Purpose |
|------|---------|
| `.spiderfoot.pid` | Tracks running process ID |
| `spiderfoot.log` | Stdout/stderr from SpiderFoot |

## License

MIT License - see [LICENSE](LICENSE)

## Credits

- **SpiderFoot** - Created by [Steve Micallef](https://github.com/smicallef) and contributors
- SpiderFoot repository: https://github.com/smicallef/spiderfoot
- SpiderFoot is licensed under MIT

This launcher script is independent utility code, not affiliated with or endorsed by the SpiderFoot project.
