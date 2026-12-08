#!/bin/bash

set -euo pipefail

# PATH for ~/.local/bin is handled by .zshenv/.zshrc, don't let the installer edit shell files
curl -LsSf https://astral.sh/uv/install.sh | env UV_NO_MODIFY_PATH=1 sh
