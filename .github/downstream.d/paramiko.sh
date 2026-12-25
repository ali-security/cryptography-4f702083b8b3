#!/bin/bash -ex

case "${1}" in
    install)
        git clone --filter=blob:none https://github.com/paramiko/paramiko
        git -C paramiko checkout -q 51eb55debf2ebfe56f38378005439a029a48225f  # seal: pin to the last commit before the 42.0.8 release (2024-06-04); HEAD has moved on 2 years
        cd paramiko
        git rev-parse HEAD
        pip install -e .
        pip install -r dev-requirements.txt
        # seal: without a Kerberos stack every GSSAPI test skips ("No GSSAPI to test");
        # install MIT krb5 + the python bindings so they run (k5test spins up a local KDC)
        sudo apt-get update
        sudo DEBIAN_FRONTEND=noninteractive apt-get install -y libkrb5-dev krb5-user krb5-kdc krb5-admin-server
        pip install gssapi==1.8.3 k5test==0.10.4 pyasn1==0.6.0  # seal: latest releases as of 2024-06-04 (the time machine serves nothing newer)
        ;;
    run)
        cd paramiko
        # seal: these 6 GSSAPI tests are broken in paramiko itself on Python 3.12 once
        # GSSAPI is installed (unittest assertEquals/assert_ aliases removed in 3.12;
        # TypeError: _parse_userauth_gssapi_token() missing 'm'), unrelated to cryptography
        echo "seal: DESELECTED paramiko GSSAPITest.test_pyasn1/test_gssapi_sspi_client/test_gssapi_sspi_server, GSSKexTest.test_gsskex_and_auth, GSSAuthTest.test_gss_auth/test_auth_trickledown: broken in paramiko on Python 3.12 (removed unittest aliases / paramiko TypeError), not cryptography"
        export PYTEST_ADDOPTS="${PYTEST_ADDOPTS:-} --deselect tests/test_gssapi.py::GSSAPITest::test_pyasn1 --deselect tests/test_gssapi.py::GSSAPITest::test_gssapi_sspi_client --deselect tests/test_gssapi.py::GSSAPITest::test_gssapi_sspi_server --deselect tests/test_kex_gss.py::GSSKexTest::test_gsskex_and_auth --deselect tests/test_ssh_gss.py::GSSAuthTest::test_gss_auth --deselect tests/test_ssh_gss.py::GSSAuthTest::test_auth_trickledown"
        # https://github.com/paramiko/paramiko/issues/1927
        inv test || inv test
        ;;
    *)
        exit 1
        ;;
esac
