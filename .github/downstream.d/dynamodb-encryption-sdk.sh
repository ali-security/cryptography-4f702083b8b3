#!/bin/bash -ex

case "${1}" in
    install)
        git clone --filter=blob:none https://github.com/awslabs/aws-dynamodb-encryption-python
        git -C aws-dynamodb-encryption-python checkout -q 4604a85658244c9449cce056b1b43648d28e288d  # seal: pin to the last commit before the 42.0.8 release (2024-06-04); HEAD has moved on 2 years
        cd aws-dynamodb-encryption-python
        git rev-parse HEAD
        pip install -e .
        pip install -r test/upstream-requirements-py311.txt
        ;;
    run)
        cd aws-dynamodb-encryption-python
        pytest -n auto test/ -m "local and not slow and not veryslow and not nope"
        ;;
    *)
        exit 1
        ;;
esac
