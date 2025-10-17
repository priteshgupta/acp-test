import asyncio
import json
import sys


async def test():
    print("Starting ACP")
    proc = await asyncio.create_subprocess_exec(
        sys.argv[1],  # ACP binary path
        stdin=asyncio.subprocess.PIPE,
        stdout=asyncio.subprocess.PIPE,
        stderr=asyncio.subprocess.PIPE,
    )

    rid, pending = 0, {}

    async def read():
        buf = ""
        while proc.returncode is None:
            chunk = await proc.stdout.read(4096)
            if not chunk:
                break
            buf += chunk.decode("utf-8", errors="ignore")
            while "\n" in buf:
                line, buf = buf.split("\n", 1)
                if line.strip():
                    try:
                        msg = json.loads(line.strip())
                        if "id" in msg and msg["id"] in pending:
                            f = pending.pop(msg["id"])
                            if "result" in msg:
                                f.set_result(msg["result"])
                            elif "error" in msg:
                                f.set_exception(Exception(msg["error"].get("message")))
                    except Exception:
                        pass

    async def send(m, p):
        nonlocal rid
        rid += 1
        f = asyncio.Future()
        pending[rid] = f
        proc.stdin.write(
            (
                json.dumps({"jsonrpc": "2.0", "id": rid, "method": m, "params": p})
                + "\n"
            ).encode()
        )
        await proc.stdin.drain()
        return await asyncio.wait_for(f, timeout=30.0)

    task = asyncio.create_task(read())
    try:
        print("Initialize")
        await send(
            "initialize",
            {
                "protocolVersion": 1,
                "clientCapabilities": {
                    "fs": {"readTextFile": True, "writeTextFile": True}
                },
            },
        )
        print("Initialized")

        print("Session/new (this is where v0.6.1+ hangs)")
        await send("session/new", {"cwd": "/workspace", "mcpServers": []})
        print("Session created")

        print("\nSuccess")
        proc.terminate()
        return True
    except asyncio.TimeoutError:
        print("\nTimeout - Session creation timed out after 30s")
        proc.kill()
        return False
    except Exception as e:
        print(f"\nError: {e}")
        proc.kill()
        return False
    finally:
        task.cancel()


sys.exit(0 if asyncio.run(test()) else 1)
