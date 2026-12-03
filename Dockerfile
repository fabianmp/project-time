FROM node:26.14.0-alpine3.24 AS build

COPY --from=ghcr.io/pnpm/pnpm:12.26.0-alpine /opt/pnpm /opt/pnpm

RUN for bin in pnpm pn pnpx pnx; do ln -s "/opt/pnpm/$bin" "/usr/local/bin/$bin"; done

WORKDIR /build

COPY pnpm-lock.yaml package.json pnpm-workspace.yaml ./

RUN pnpm install

COPY . ./

RUN pnpm build


FROM alpine:3.24.4

RUN <<EOF
adduser --disabled-password --gecos --disabled-login app
mkdir -p /app/pb_public /app/pb_data
chown -R app:app /app
EOF

RUN apk add --no-cache unzip wget

RUN <<EOF
set -e
POCKETBASE_VERSION=0.42.3
cd /tmp
wget -O pocketbase.zip https://ganigeorgiev.com/meta/pocketbase/pocketbase/download/v${POCKETBASE_VERSION}/pocketbase_${POCKETBASE_VERSION}_linux_amd64.zip
unzip pocketbase.zip
mv pocketbase /usr/local/bin/
rm pocketbase.zip
EOF

COPY entrypoint.sh /entrypoint.sh

COPY --from=build /build/dist/ /app/pb_public/

USER app
WORKDIR /app
VOLUME /app/pb_data
EXPOSE 8080

ENTRYPOINT ["/entrypoint.sh"]
CMD ["pocketbase", "serve", "--http=0.0.0.0:8080"]
