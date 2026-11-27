# Patched acg-faka for Altare.
#
# Why: the official image's last layer (layer 37) replaces several real
# directories under /var/www/html with symlinks pointing at /data
# (config, kernel/Install, assets/cache, app/Plugin, app/Pay,
# app/View/User/Theme, runtime). Altare's image unpacker fails on that
# layer with tar "File exists" (symlink over an already-extracted
# directory), so the app can never install there -- seen on both the
# Bangkok and Stockholm nodes, and again on Reinstall.
#
# Fix: build-time symlinks are removed and the real directories are
# restored from /opt/acg-skel, so the image contains no symlink-over-
# directory entries and unpacks cleanly. The entrypoint recreates the
# exact same symlinks at container start (after seeding /data from the
# skeleton), so persistence behaviour is unchanged: everything the site
# writes still lands in the /data volume.
FROM ghcr.io/lizhipay/acg-faka:latest

COPY entrypoint.sh /usr/local/bin/acg-faka-entrypoint

RUN set -eux; \
    for pair in \
        "config:config" \
        "kernel/Install:install" \
        "assets/cache:assets_cache" \
        "app/Plugin:plugins" \
        "app/Pay:pay" \
        "app/View/User/Theme:themes" \
        "runtime:runtime" \
    ; do \
        src="/var/www/html/${pair%%:*}"; \
        name="${pair##*:}"; \
        rm "${src}"; \
        cp -a "/opt/acg-skel/${name}" "${src}"; \
    done; \
    chown -R www-data:www-data /var/www/html; \
    chown www-data:www-data /var/www/html; \
    chmod 755 /var/www/html; \
    chmod +x /usr/local/bin/acg-faka-entrypoint
