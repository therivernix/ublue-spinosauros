# Install llmman and start its Homebrew service now and at login
spino-install-llmman:
    #!/usr/bin/env bash
    set -e

    brew install llmmanorg/tap/llmman
    brew services start llmmanorg/tap/llmman
