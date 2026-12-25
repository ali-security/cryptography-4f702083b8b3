#!/bin/bash -ex

case "${1}" in
    install)
        git clone --filter=blob:none https://github.com/awslabs/aws-encryption-sdk-python
        git -C aws-encryption-sdk-python checkout -q e55db0a249599d82c66c46c4dd17057625e8a93c  # seal: pin to the last commit before the 42.0.8 release (2024-06-04); HEAD has moved on 2 years
        cd aws-encryption-sdk-python
        git rev-parse HEAD
        pip install -e .
        pip install -r test/upstream-requirements-py311.txt
        ;;
    run)
        cd aws-encryption-sdk-python
        pytest -m local test/
        ;;
    *)
        exit 1
        ;;
esac
