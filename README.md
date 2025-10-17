# ACP Regression Test

Reproduces regression where `@zed-industries/claude-code-acp` v0.6.1+ times out on session creation while v0.6.0 works.

## Usage

Build the image:
```bash
./build-and-run.sh
```

Run the container:
```bash
docker run -it --rm acp-regression-test
```

Inside container:
```bash
claude          # login, then exit with Ctrl+C twice
/test.sh        # run test
```

Expected: v0.6.0 passes, v0.6.1 times out on session/new
