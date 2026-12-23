#!/bin/sh

set -eu

# Tridactyl's native messenger: lets Firefox's Tridactyl read ~/.config/tridactyl/tridactylrc
# and open text fields in an external editor (:editor)
curl -fsSL https://raw.githubusercontent.com/tridactyl/native_messenger/master/installers/install.sh | sh
