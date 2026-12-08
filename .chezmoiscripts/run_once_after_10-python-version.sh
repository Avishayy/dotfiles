#!/bin/bash

set -eufo pipefail

# nvim uses 3.11 in my setup, so keep the default python in sync across machines.
# uv downloads a prebuilt python (no compiling) and --default also installs
# python/python3 into ~/.local/bin

VERSION="3.11"

export PATH="$HOME/.local/bin:$PATH"

uv python install --default "$VERSION"
