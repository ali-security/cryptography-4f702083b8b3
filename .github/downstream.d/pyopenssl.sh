#!/bin/bash -ex

case "${1}" in
    install)
        git clone --filter=blob:none https://github.com/pyca/pyopenssl
        git -C pyopenssl checkout -q d9f2c46de70c1aee20a4309424d9f506b7aae68e  # seal: pin to the last commit before the 42.0.8 release (2024-06-04); HEAD has moved on 2 years
        cd pyopenssl
        git rev-parse HEAD
        pip install -e ".[test]"
        ;;
    run)
        cd pyopenssl
        pytest tests
        ;;
    *)
        exit 1
        ;;
esac
