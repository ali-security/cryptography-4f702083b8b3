#!/bin/bash -ex

case "${1}" in
    install)
        git clone --filter=blob:none https://github.com/secdev/scapy
        git -C scapy checkout -q b4bf3d62d5aa6f160a0768ca3ad598fb415f0994  # seal: pin to the last commit before the 42.0.8 release (2024-06-04); HEAD has moved on 2 years
        cd scapy
        git rev-parse HEAD
        pip install tox
        ;;
    run)
        cd scapy
        # this tox case uses sitepackages=true to use local cryptography
        tox -qe cryptography
        ;;
    *)
        exit 1
        ;;
esac
