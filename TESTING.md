# 4.1 verification

Local runtime: Node v22.16.0 (unit tests only; application Bedrock requires Node 24+).
Final `node --test`: 133 passed, zero failures in each of three successive runs (399 executions). Includes simulated packet flood, input tick progression, server-owned position filtering, sneak transition flags, dimension/respawn pause, stop/kick cleanup, recovery on worker RPC, existing Java and Bedrock menus, storage, guard and authentication regression tests.
All JavaScript source and shell scripts passed syntax checks.
Chromium menu smoke test: 360px, 390px, 800px and simultaneous two-account menu routing passed. This browser test checks menu functionality, not server acknowledgement of sneak.

Not verified: real Bedrock packet encoder roundtrip in this environment (npm registry DNS EAI_AGAIN), Android native runtime, live Minecraft login, farm stability, physics prediction, or server confirmation of sneak. The VPS upgrade script stages tests and checks the installed real Bedrock 1.26.60 serializer before modifying live source. Failure stops the upgrade. The stationary controller is experimental and disabled by default; server kicks remain terminal. No claim of a permanent End of stream or NBT decoder fix.
