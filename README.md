# ARQOP Mydogecoin Core image

[![Image build](https://github.com/arqop/docker-mydogecoin/actions/workflows/publish.yml/badge.svg)](https://github.com/arqop/docker-mydogecoin/actions/workflows/publish.yml)

This repository builds `ghcr.io/arqop/mydogecoin` for `linux/amd64` from the ARQOP fork [`arqop/mydogecoin`](https://github.com/arqop/mydogecoin), pinned to commit `c1f88292e8da2852fd20b96050b27ef490638c14`. The codeload source archive SHA-256 is `50f9549d41e1d32d91441a2379fd7036e151b3127cc165584af3187f2143650d`.

The image builds the daemon and CLI on Ubuntu 24.04, disables the GUI, wallet, tests, and UPnP, retains the upstream COPYING notice, checks runtime shared-library links, runs as UID/GID 10001, and line-buffers daemon output. Miningcore uses Mydogecoin Core's `createauxblock` and `submitauxblock` RPCs, which take the payout script as a request parameter and do not require the daemon wallet.

## Compose

`compose.yaml` publishes P2P TCP 22777. RPC TCP 22776 is reachable only over the internal Zetacoin RPC backend network. The node reads its credentials and RPC settings from `mydogecoin.conf` in the mounted data directory.
