#!/bin/bash
set -e

cd "$(dirname "$0")"

echo "========================================"
echo "Building ACP Regression Test Image"
echo "========================================"
echo ""

docker build --no-cache -t acp-regression-test .

echo ""
echo "========================================"
echo "Build complete"
echo "========================================"
echo ""
echo "To run:"
echo "  docker run -it --rm acp-regression-test"
echo ""
echo "Inside container:"
echo "  claude           # login, then exit with Ctrl+C twice"
echo "  /test.sh         # run test"
echo ""
