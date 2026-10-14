#!/bin/bash

set -eufo pipefail

# Not sure if I should really use this script, or let each machine do it,
# I did this because nvim uses 3.11 in my setup and this didn't sync with the others machines

VERSION="3.11"

export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"

pyenv install --skip-existing $VERSION
pyenv global $VERSION
