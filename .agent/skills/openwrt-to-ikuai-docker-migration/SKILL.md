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

### 3. iKuai Router Integration Strategy
Standardize "Auto-Discovery" and "Auto-Activation" methods for iKuai users:
- **Recommended (Combined DNS + DHCP)**:
    - **DNS Reverse Proxy**: Map a service-specific hostname (e.g., `vlmcsd`) to the container IP.
    - **DHCP Option 15**: Set the local domain suffix to `lan` to ensure hostname resolution works seamlessly.
- **Manual Fallback**: Provide explicit command-line examples for Windows/Office or specific client types.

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
