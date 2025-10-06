FROM python:3.12-alpine

# Install runtime dependencies, build Flower from local sources, and keep the
# resulting image lean by removing build-only packages afterwards.
WORKDIR /tmp/src
COPY . .
RUN set -eux; \
    apk add --no-cache ca-certificates tzdata; \
    update-ca-certificates; \
    apk add --no-cache --virtual .build-deps build-base; \
    pip install --upgrade pip; \
    pip install --no-cache-dir redis .; \
    apk del .build-deps; \
    rm -rf /root/.cache/pip /tmp/src

# PYTHONUNBUFFERED: Force stdin, stdout and stderr to be totally unbuffered (equivalent to `python -u`)
# PYTHONHASHSEED: Enable hash randomization (equivalent to `python -R`)
# PYTHONDONTWRITEBYTECODE: Do not write byte files to disk, since we maintain it as readonly (equivalent to `python -B`)
ENV PYTHONUNBUFFERED=1 PYTHONHASHSEED=random PYTHONDONTWRITEBYTECODE=1

# Default port
EXPOSE 5555

ENV FLOWER_DATA_DIR /data
ENV PYTHONPATH ${FLOWER_DATA_DIR}

WORKDIR /

# Add a user with an explicit UID/GID and create necessary directories
RUN set -eux; \
    addgroup -g 1000 flower; \
    adduser -u 1000 -G flower flower -D; \
    mkdir -p "$FLOWER_DATA_DIR"; \
    chown flower:flower "$FLOWER_DATA_DIR"

USER flower

WORKDIR $FLOWER_DATA_DIR

VOLUME $FLOWER_DATA_DIR

CMD ["celery", "flower"]
