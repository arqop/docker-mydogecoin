# ARQOP Mydogecoin Core image

[![Image build](https://github.com/arqop/docker-mydogecoin/actions/workflows/publish.yml/badge.svg)](https://github.com/arqop/docker-mydogecoin/actions/workflows/publish.yml)

This repository builds `ghcr.io/arqop/mydogecoin` for `linux/amd64` from the ARQOP fork [`arqop/mydogecoin`](https://github.com/arqop/mydogecoin), pinned in the Dockerfile by source commit and codeload archive SHA-256. The fork includes a Boost 1.83 compatibility fix for the genesis notification connection.

The image builds the daemon and CLI on Ubuntu 24.04 with the Berkeley DB 5.3 wallet, disables the GUI, tests, and UPnP, retains the upstream COPYING notice, checks runtime shared-library links, runs as UID/GID 10001, and line-buffers daemon output. Miningcore uses Mydogecoin Core's `createauxblock` and `submitauxblock` RPCs; the configured wallet remains available for PPLNS payouts.

## Compose

`compose.yaml` is a service fragment included by Elias's `/mnt/disk6/arqop/compose.yaml`; this keeps the generated container under the fleet's `arqop-stack` Compose project. It publishes P2P TCP 22777. RPC TCP 22776 is reachable only over the internal Zetacoin RPC backend network. The node reads its credentials and RPC settings from `mydogecoin.conf` in the mounted data directory. The deployment pins the GitHub Actions image digest.
