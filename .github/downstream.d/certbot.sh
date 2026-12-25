#!/bin/bash -ex

case "${1}" in
    install)
        git clone --filter=blob:none https://github.com/certbot/certbot
        git -C certbot checkout -q 0c49ab462fe6c321220f5cb1a1e71b015a02141e  # seal: pin to the last commit before the 42.0.8 release (2024-06-04); HEAD has moved on 2 years
        cd certbot
        git rev-parse HEAD
        tools/pip_install.py -e ./acme[test]
        tools/pip_install.py -e ./certbot[test]
        pip install -U pyopenssl
        ;;
    run)
        cd certbot
        # Ignore some warnings for now since they're now automatically promoted
        # to errors. We can probably remove this when acme gets split into
        # its own repo
        pytest -Wignore certbot --junitxml=/tmp/seal-certbot.xml
        pytest acme --junitxml=/tmp/seal-acme.xml
        # seal: repeat both runs' totals and skip reasons as the job's last output
        # (the certbot run's -rs block scrolls above the acme run's output)
        echo "seal: certbot"
        python "${GITHUB_WORKSPACE}/.github/bin/seal_skip_report.py" /tmp/seal-certbot.xml
        echo "seal: acme"
        python "${GITHUB_WORKSPACE}/.github/bin/seal_skip_report.py" /tmp/seal-acme.xml
        ;;
    *)
        exit 1
        ;;
esac
