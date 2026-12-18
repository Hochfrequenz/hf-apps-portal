# hf-apps-portal: the static landing page at https://hochfrequenz.app.
#
# No build step: the page is plain HTML and CSS. nginx-unprivileged already runs as uid 101 on
# port 8080, which lets the hf-apps-collection stack run it read-only with all capabilities
# dropped.
FROM nginxinc/nginx-unprivileged:1.29-alpine@sha256:0c79d56aee561a1d81c63f00eee5fb5fe29279560cdc55e91425133104c7fbe6

# Set by the publish workflow to the release tag and commit; shown at /version.json.
ARG VERSION=dev
ARG COMMIT=unknown

COPY --chown=nginx:nginx docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --chown=nginx:nginx site/ /usr/share/nginx/html/
# The base image runs as uid 101, which may not write into the web root; write as root and
# switch back.
USER root
RUN printf '{"version":"%s","commit":"%s"}\n' "$VERSION" "$COMMIT" > /usr/share/nginx/html/version.json \
    && chown 101:101 /usr/share/nginx/html/version.json
USER 101

EXPOSE 8080
