# acg-faka-altare

Patched [acg-faka](https://github.com/lizhipay/acg-faka) image that installs
on [Altare](https://altare.gg/).

## Why this exists

The official image's last layer replaces several real directories under
`/var/www/html` with symlinks to `/data` (config, kernel/Install,
assets/cache, app/Plugin, app/Pay, app/View/User/Theme, runtime).
Altare's image unpacker fails on that layer with `tar: File exists`
(symlink over an already-extracted directory), so the app can never
install there. This was reproduced on the Bangkok and Stockholm nodes
and again on Reinstall.

## The fix

- Build time: the symlinks are removed and the real directories are
  restored from `/opt/acg-skel`, so the image contains no
  symlink-over-directory entries and unpacks cleanly.
- Container start: the patched `entrypoint.sh` recreates the exact same
  symlinks (after seeding `/data` from the skeleton), so persistence
  behaviour is unchanged — everything the site writes still lands in
  the `/data` volume.

## Image

Built automatically by GitHub Actions on every push to `main`:

```
ghcr.io/zz0921/acg-faka-altare:latest
```

Use it in Altare as a Docker App image (port 80, persistent `/data`),
exactly like the official image.
