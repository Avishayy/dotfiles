#!/bin/bash

set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"

echo "Installing python poetry"
uv tool install poetry
