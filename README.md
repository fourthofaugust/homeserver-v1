# Home Server v1 Infrastructure as Code (IaC)

This repository contains a fully reproducible home server setup using Docker.

## Structure

- **plex/** → Docker Compose setup for Plex Media Server
- **immich/** → Docker Compose setup for Immich (photo/video backup)
- **twingate/** → Docker Compose setup for Twingate client
- **setup.sh** → Script to install dependencies and start all services

## Prerequisites

- Ubuntu Server 22.04 / 24.04
- 256GB NVMe (system drive)
- Optional SATA SSD or external drives mounted under `/srv/media`
- Git installed
- Docker & Docker Compose

## Setup Steps

1. Clone this repo on your server:
```bash
git clone https://github.com/fourthofaugust/homeserver-v1.git
cd homeserver-v1
