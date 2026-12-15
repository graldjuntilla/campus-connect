FROM ghcr.io/cirruslabs/flutter:stable AS build

ARG BASE_URL
RUN test -n "$BASE_URL" || (echo "ERROR: BASE_URL build variable is required (e.g. https://your-api.onrender.com/api/v1)" && exit 1)

WORKDIR /app

COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .
RUN flutter build web --release --no-wasm-dry-run --dart-define=BASE_URL="${BASE_URL}"

FROM nginx:1.27-alpine

ENV PORT=8080

COPY nginx.conf.template /etc/nginx/templates/default.conf.template
COPY --from=build /app/build/web /usr/share/nginx/html

EXPOSE 8080
