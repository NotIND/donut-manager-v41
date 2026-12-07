# Donut Manager 4.1 (experimental)

This release builds on the 4.0 Bedrock reliability and farm/recovery hotfixes. See INSTALL_4.1.txt for installation and upgrade, and TESTING.md for limitations.

- Experimental stationary `player_auth_input` controller for Bedrock 1.26.60 only. Tracks the server's own-player position, acknowledges own teleport once, sends sneak start/hold/release flags, stops on close/kick, pauses on dimension/respawn until a fresh own-player position. No movement physics or prediction engine. Disabled by default; opt in per stopped account on a permitted test server. All other versions retain previous behavior.
- Home recovery settings apply on isolated workers as well as the dashboard process. Delay remains 23–30 seconds. Once attempted, a new command is saved for the next connection. Disabling cancels pending command.
- Retains bounded inventory decoder handling and optional unused block-actor filtering (headless 1.26.45/1.26.60) from previous hotfix. This is not a repair of the NBT library. Explicit kicks/auth failures remain terminal.
- Termux LAN mode: private IPv4 only, loopback dashboard, no proxies or VPN slot routing; it is not a replacement for the VPS isolated-worker environment.
- VPS upgrade from existing 4.0 only via source-only script. Existing credentials, account store, VPN settings, services, runtime dependencies remain untouched by source copy. Bots briefly disconnect. Live server support and Android runtime not verified.

The previous 4.0 release supports new Linux deployments through install.sh. Follow the existing setup requirements for isolated VPN workers; use only with server permission. Do not run install.sh for an in-place upgrade.
