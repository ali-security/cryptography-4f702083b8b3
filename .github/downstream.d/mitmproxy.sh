#!/bin/bash -ex

case "${1}" in
    install)
        git clone --filter=blob:none https://github.com/mitmproxy/mitmproxy
        git -C mitmproxy checkout -q bd39c7b96fd74f0ff83d69acf93898dbcdce9310  # seal: pin to the last commit before the 42.0.8 release (2024-06-04); HEAD has moved on 2 years
        cd mitmproxy
        git rev-parse HEAD
        pip install -e ".[dev]"
        ;;
    run)
        cd mitmproxy
        pytest test
        ;;
    *)
        exit 1
        ;;
esac
