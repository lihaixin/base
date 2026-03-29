---
name: openwrt-to-ikuai-docker-migration
description: Migrating OpenWrt plugins/services to standardized Docker images for iKuai routers.
---

# OpenWrt to iKuai Docker Migration Skill

This skill provides a standardized workflow for migrating services originally designed as OpenWrt plugins/packages (e.g., vlmcsd, ttyd, realm) into Docker images optimized for iKuai routers, following the `lihaixin/base` architecture.

## Workflow Overview

### 1. Research & Component Identification
- **Standard**: Identify the core C/Go/Rust binary behind the LuCI app (e.g., `vlmcsd` instead of `luci-app-vlmcsd`).
- **Binary Compatibility**: Ensure the binary can be compiled for `musl` libc (standard in Alpine Linux).

### 2. Standardized Docker Architecture
- **Base Image**: Always start with `lihaixin/base:latest`.
- **DOCKERID**: Define a unique service identifier in the Dockerfile (e.g., `ENV DOCKERID=kms`).
- **Multi-Stage Builds**:
    - **Builder Stage**: Use a raw compiler image (e.g., `alpine:latest` or `golang:alpine`) to compile the binary from source. This ensures a clean, minimal final image.
    - **Final Stage**: Copy only the compiled binary to the `base` image.
- **Service Command**: Use the `CMD` instruction to run the service in the foreground (e.g., `CMD ["vlmcsd", "-D", "-d", "-v"]`).

### 3. Service Networking & Integration Strategy
Define how the service interacts with the iKuai router environment:
- **DNS Discovery**: If the service supports auto-discovery (like KMS), map a static hostname in `DNS 反向代理`.
- **DHCP Coordination**: Use `DHCP Option 15 (Domain Name)` to synchronize client-side domain suffixes with the router's internal resolution.
- **Port Mapping**: Explicitly document standard ports and whether `network_mode: host` is required for proper iKuai integration.
- **Client Configuration**: Provide both "Zero-Config" (auto) and "Manual Fallback" instructions in the README.


### 4. Documentation Standards
Follow the `DOCS_TEMPLATE.md` guidelines:
- **README.md**: English version for the primary account.
- **README_ikuaiapp.md**: Chinese version for the project-specific account.
- **Content**: Focus on "Project Introduction" and "Docker Compose Usage", avoiding internal foundation details (e.g., no mention of `lihaixin/base`).

### 5. Automated Build & Distribution
- **CI/CD**: Create a GitHub Actions workflow in `.github/workflows/Auto-Docker-Build-[service].yml`.
- **Multi-Arch**: Build for `amd64` and `arm64` by default.
- **Dual Distribution**: Push to both `lihaixin` and `ikuaiapp` Docker Hub accounts with identical tags.

## Usage Example
When asked to migrate a new OpenWrt plugin:
1. Search specifically for the underlying C/binary source.
2. Draft an implementation plan including iKuai-specific DNS/DHCP integration.
3. Use the multi-stage Docker build pattern.
4. Generate documentation according to the `DOCS_TEMPLATE.md`.
