#!/bin/bash
export LD_LIBRARY_PATH=/tmp/libs/usr/lib/x86_64-linux-gnu:$LD_LIBRARY_PATH
exec /tmp/godot/Godot_v4.7.2-stable_linux.x86_64 "$@"