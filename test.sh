#!/bin/bash
set -e

echo "========================================"
echo "ACP Regression Test"
echo "========================================"
echo ""

# Test a specific ACP version
test_version() {
    local version=$1
    local acp_bin=$2

    echo "========================================="
    echo "Testing v$version"
    echo "========================================="

    # Run test
    python3 /test_acp.py "$acp_bin"
    RESULT=$?

    echo ""
    if [ $RESULT -eq 0 ]; then
        echo "v$version PASSED"
        return 0
    else
        echo "v$version FAILED"
        return 1
    fi
}

# Test v0.6.0 (should work)
test_version "0.6.0" "claude-code-acp"
R060=$?

echo ""
echo "Waiting 3 seconds before next test..."
echo ""
sleep 3

# Test v0.6.1 (should fail)
test_version "0.6.1" "/opt/acp-061/bin/claude-code-acp"
R061=$?

echo ""
echo "========================================="
echo "Final Results"
echo "========================================="
echo "v0.6.0: $([ $R060 -eq 0 ] && echo 'PASS' || echo 'FAIL')"
echo "v0.6.1: $([ $R061 -eq 0 ] && echo 'PASS' || echo 'FAIL')"
echo ""

if [ $R060 -eq 0 ] && [ $R061 -ne 0 ]; then
    echo "Regression confirmed"
    echo "v0.6.0 works but v0.6.1 times out on session creation"
    exit 1
elif [ $R060 -ne 0 ]; then
    echo "v0.6.0 also failed - check if logged in"
    exit 2
else
    echo "Both versions work"
    exit 0
fi
