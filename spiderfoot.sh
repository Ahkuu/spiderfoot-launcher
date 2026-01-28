#!/bin/bash
#
# SpiderFoot Launcher Script
# A simple service manager for SpiderFoot OSINT automation tool
#
# SpiderFoot: https://github.com/smicallef/spiderfoot
# SpiderFoot is created by Steve Micallef and licensed under MIT
#
# This launcher script is independent utility code, not part of SpiderFoot.
# License: MIT
#
# Usage: spiderfoot.sh {start|stop|restart|status|logs|modules}
#

SPIDERFOOT_DIR="$HOME/spiderfoot"
VENV="$SPIDERFOOT_DIR/venv"
HOST="127.0.0.1"
PORT="5001"
PIDFILE="$SPIDERFOOT_DIR/.spiderfoot.pid"

start() {
    if [ -f "$PIDFILE" ] && kill -0 $(cat "$PIDFILE") 2>/dev/null; then
        echo "SpiderFoot is already running (PID: $(cat $PIDFILE))"
        echo "Access: http://$HOST:$PORT"
        return 1
    fi

    echo "Starting SpiderFoot..."
    cd "$SPIDERFOOT_DIR"
    source "$VENV/bin/activate"
    nohup python3 ./sf.py -l "$HOST:$PORT" > "$SPIDERFOOT_DIR/spiderfoot.log" 2>&1 &
    echo $! > "$PIDFILE"
    sleep 2

    if kill -0 $(cat "$PIDFILE") 2>/dev/null; then
        echo "SpiderFoot started (PID: $(cat $PIDFILE))"
        echo "Access: http://$HOST:$PORT"
        echo "Logs: $SPIDERFOOT_DIR/spiderfoot.log"
    else
        echo "Failed to start SpiderFoot. Check logs:"
        tail -20 "$SPIDERFOOT_DIR/spiderfoot.log"
        rm -f "$PIDFILE"
        return 1
    fi
}

stop() {
    if [ ! -f "$PIDFILE" ]; then
        echo "SpiderFoot is not running (no PID file)"
        # Try to find and kill anyway
        pkill -f "sf.py" 2>/dev/null && echo "Killed orphan process"
        return 0
    fi

    PID=$(cat "$PIDFILE")
    if kill -0 "$PID" 2>/dev/null; then
        echo "Stopping SpiderFoot (PID: $PID)..."
        kill "$PID"
        sleep 2
        if kill -0 "$PID" 2>/dev/null; then
            echo "Force killing..."
            kill -9 "$PID"
        fi
        echo "SpiderFoot stopped"
    else
        echo "SpiderFoot process not found"
    fi
    rm -f "$PIDFILE"
}

status() {
    if [ -f "$PIDFILE" ] && kill -0 $(cat "$PIDFILE") 2>/dev/null; then
        echo "SpiderFoot is running (PID: $(cat $PIDFILE))"
        echo "Access: http://$HOST:$PORT"

        # Check if web UI is responding
        if curl -s -o /dev/null -w "" "http://$HOST:$PORT/" 2>/dev/null; then
            echo "Web UI: responding"
        else
            echo "Web UI: not responding"
        fi
    else
        echo "SpiderFoot is not running"
        rm -f "$PIDFILE" 2>/dev/null
    fi
}

restart() {
    stop
    sleep 1
    start
}

logs() {
    if [ -f "$SPIDERFOOT_DIR/spiderfoot.log" ]; then
        tail -f "$SPIDERFOOT_DIR/spiderfoot.log"
    else
        echo "No log file found"
    fi
}

modules() {
    cd "$SPIDERFOOT_DIR"
    source "$VENV/bin/activate"
    python3 ./sf.py -M | less
}

case "$1" in
    start)
        start
        ;;
    stop)
        stop
        ;;
    restart)
        restart
        ;;
    status)
        status
        ;;
    logs)
        logs
        ;;
    modules)
        modules
        ;;
    *)
        echo "SpiderFoot Launcher"
        echo ""
        echo "Usage: $0 {start|stop|restart|status|logs|modules}"
        echo ""
        echo "Commands:"
        echo "  start    - Start SpiderFoot web server"
        echo "  stop     - Stop SpiderFoot"
        echo "  restart  - Restart SpiderFoot"
        echo "  status   - Check if SpiderFoot is running"
        echo "  logs     - Tail the log file"
        echo "  modules  - List available modules"
        ;;
esac
