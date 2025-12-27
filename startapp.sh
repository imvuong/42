#!/bin/bash -x

export DISPLAY=:1

# Verify 42 binary exists (working directory is already set to /42)
if [ ! -f "./42" ]; then
    echo "Error: 42 binary not found in $(pwd)"
    echo "Looking for 42 binary..."
    find . -name "42" -type f -executable 2>/dev/null || true
    echo "Container will continue running for debugging..."
    # Don't exit - let container stay alive for debugging
fi

# Verify NOS3InOut directory exists
if [ ! -d "NOS3InOut" ]; then
    echo "Error: NOS3InOut directory not found in $(pwd)"
    echo "Current directory contents:"
    ls -la
    echo "Container will continue running for debugging..."
    # Don't exit - let container stay alive for debugging
fi

# Run 42 with NOS3InOut directory as argument if both exist
if [ -f "./42" ] && [ -d "NOS3InOut" ]; then
    echo "Starting 42 with NOS3InOut in $(pwd)..."
    # Start 42 directly in the background (not inside xterm) so graphics windows can initialize properly
    ./42 NOS3InOut > /tmp/42.log 2>&1 &
    # Start an xterm for manual access/debugging
    xterm 2>&1 || echo "Warning: Failed to start xterm" &
else
    echo "Cannot start 42 application - missing binary or NOS3InOut directory"
    echo "Starting xterm for manual debugging..."
    xterm 2>&1 || echo "Warning: Failed to start xterm" &
fi

# Keep container running
tail -f /dev/null
