# Docker Images Builder & Distributor

This repository is primarily used for unified management, automated building, and cross-account distribution of Docker images. The repository leverages GitHub Actions to drive CI/CD, automatically converting Dockerfiles of various applications into multi-architecture images and publishing them to the cloud.

## 🎯 Distribution Strategy

All built images are simultaneously distributed (pushed) to two different Docker Hub accounts:
- **`lihaixin`**: Personal primary account.
- **`ikuaiapp`**: Project-specific account.

Regardless of which namespace you pull the image from (e.g., `lihaixin/base` or `ikuaiapp/base`), the image content and version tags you receive are completely identical.

## 🏗️ Repository Structure

The repository adopts a flat multi-directory structure, where each top-level folder represents an independent Docker image project.

### 1. Base Image: `base/`
- **Role**: This directory contains the build logic for the core base image.
- **Dependency**: It serves as the base environment for most other services in this repository.
- **Artifacts**: Built as `lihaixin/base` and `ikuaiapp/base`.

### 2. Independent Service Images: `realm/`, `openclaw/`, etc.
- **Role**: Each folder provides containerized packaging for a specific application or service.
- **Dependency Reference**: Unless specifically declared in the `Dockerfile`, these application images default to running and building on top of the `lihaixin/base` image.
- **Base Entrypoint Behavior**: By default, all independent service images will call the `entry` program inherited from the `base` image. You can disable this default `entry` program by setting the environment variable `BASE=me`.

## ⚙️ CI/CD & Documentation

### Independent Automated Builds
Each independent service has its own dedicated GitHub Actions workflow file under `.github/workflows/`.
> For example: The workflow corresponding to the `realm` directory is `.github/workflows/Auto-Docker-Build-realm.yml`.

The workflow listens for code changes in the corresponding directory. Once a push operation occurs, it will build and push the image to both `lihaixin` and `ikuaiapp` accounts respectively.

### Docker Hub Homepage Description Mechanism
To accommodate different display needs under distinct accounts, a special synchronization strategy is designed for the repository description pages:
- **Default/Personal Account (`lihaixin/...`)**: Automatically fetches and displays `README.md` from each directory.
- **Project Account (`ikuaiapp/...`)**: The system automatically reads and syncs the `README_ikuaiapp.md` file from that directory to Docker Hub. This allows the display homepages for both accounts to be independently customized and controlled.

## ⚠️ Image Versioning Rules

**Important Requirement**: Whether it is a base image, an independent service image, or a referenced image, **an explicit image version MUST be specified**. 

## ⚠️ Independent Image Development Rules

**Important Requirement**: When creating an independent service image based on `base`, **you MUST NOT explicitly call `entry/runfile` or write a custom `entrypoint.sh`**. 
Instead, rely entirely on the inherited `ENTRYPOINT` from the base image and define your application's startup command using a standard `CMD` instruction (e.g., `CMD ["sh", "-c", "my-app"]`). The base `entrypoint.sh` will automatically run the underlying `entry` validation logic silently in the background before moving your `CMD` to the foreground process. This ensures the validation mechanisms remain completely transparent to downstream users.

## 🚀 Usage Examples

Below are standard examples of how to run the images from this repository (using the `base` image as an example).

### 1. Using `docker run`

```bash
docker pull lihaixin/base:latest
docker stop base && docker rm base 
docker run -itd \
  --name base \
  --restart=always \
  --privileged \
  --pid=host \
  --net=host \
  lihaixin/base:latest
```

### 2. Using `docker-compose`

Create a `docker-compose.yml` file:

```yaml
version: '3.8'

services:
  base:
    image: lihaixin/base:latest
    container_name: base
    restart: always
    privileged: true
    pid: "host"
    network_mode: "host"
```

Then start the service:

```bash
docker-compose up -d
```

---
*Powered by GitHub Actions*