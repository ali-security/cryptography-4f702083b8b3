#!/bin/bash -ex

case "${1}" in
    install)
        git clone --filter=blob:none https://github.com/certbot/josepy
        git -C josepy checkout -q db4d13579f3e54b54229f03e7b2c2b494902be84  # seal: pin to the last commit before the 42.0.8 release (2024-06-04); HEAD has moved on 2 years
        cd josepy
        git rev-parse HEAD
        curl -sSL https://install.python-poetry.org | POETRY_VERSION=1.8.3 python3 -  # seal: installer defaults to the 2026 Poetry (no `export` built in); 1.8.3 was current at the 42.0.8 release
        "${HOME}/.local/bin/poetry" export -f constraints.txt --dev --without-hashes -o constraints.txt
        pip install -e . pytest -c constraints.txt
        ;;
    run)
        cd josepy
        pytest tests
        ;;
    *)
        exit 1
        ;;
esac
