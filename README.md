# kodi-rk322x

Kodi (Debian's, untouched) with hardware video decoding on RK322x TV boxes.

- **libavcodec**: Debian's ffmpeg 7.1.6 source, unmodified, configured with
  `--enable-rkmpp`. FFmpeg's own `rkmpp` decoders (h264/hevc/vp8/vp9) output
  DRM PRIME frames, which Kodi's DRMPRIME decoder and renderer use directly.
- **libmpp**: Rockchip's userspace (`rockchip-linux/mpp`, pinned commit),
  unmodified.
- The kernel side (`rkmppw`, Mali) comes from `tvbox-rk322x-drivers`.

The package diverts Debian's `libavcodec.so.61.*` file (it is not overwritten)
and puts its own next to it; removing the package gives Debian's back.
Built on GitHub Actions (armhf cross build in `debian:trixie`).
