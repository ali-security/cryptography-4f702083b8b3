#!/bin/bash -ex

case "${1}" in
    install)
        VERSION=24.1.0  # seal: latest pyOpenSSL release as of the 42.0.8 release (2024-06-04); was: $(curl https://pypi.org/pypi/pyOpenSSL/json | jq -r .info.version)
        git clone https://github.com/pyca/pyopenssl
        cd pyopenssl
        git checkout "$VERSION"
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
