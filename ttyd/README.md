# ttyd Docker Image

Share your terminal over the web.

This is an automated Docker build for [tsl0922/ttyd](https://github.com/tsl0922/ttyd), based on `lihaixin/base`.

## Features
- Built on top of libuv and WebGL2 for speed
- Fully-featured terminal with CJK and IME support
- Run any custom command with options
- Cross platform: macOS, Linux, FreeBSD/OpenBSD, OpenWrt, Windows

## Usage

Run the container:

```bash
docker run -d --name ttyd -p 7681:7681 lihaixin/ttyd:latest
```

Then visit `http://localhost:7681` in your browser.

By default, it will run `bash`. You can specify a different command via the `TTYD_CMD` environment variable:

```bash
docker run -d --name ttyd -p 7681:7681 -e TTYD_CMD="tmux" lihaixin/ttyd:latest
```

### Base Entrypoint Behavior

By default, this image calls the `entry` program inherited from the `base` image. You can disable this default `entry` program by setting the environment variable `BASE=me`:

```bash
docker run -d --name ttyd -p 7681:7681 -e BASE="me" lihaixin/ttyd:latest
```

## Architectures

This image supports multi-architecture builds, including `amd64` and `arm64`.
