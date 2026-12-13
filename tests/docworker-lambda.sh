#!/bin/sh
# Smoke tests for the docworker-lambda image

. /tests/lib.sh

test_python
test_docworker
test_figures
check "Lambda runtime libraries import" python -c "import awslambdaric, boto3, s3transfer"
check "Python is not marked externally managed" python -c \
    "import pathlib, sysconfig; assert not (pathlib.Path(sysconfig.get_path('stdlib')) / 'EXTERNALLY-MANAGED').exists()"
check "aws-lambda-rie is removed" sh -c '[ ! -e /usr/local/bin/aws-lambda-rie ]'

finish
