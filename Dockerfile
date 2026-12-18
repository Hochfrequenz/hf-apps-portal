# hf-apps-portal: the static landing page at https://hochfrequenz.app.
#
# No build step: the page is plain HTML and CSS. nginx-unprivileged already runs as uid 101 on
# port 8080, which lets the hf-apps-collection stack run it read-only with all capabilities
# dropped.
FROM nginxinc/nginx-unprivileged:1.31-alpine@sha256:b5047b9b76845eac124358373c6852377c52e4b05834a47647e955dd91cb8f1e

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
