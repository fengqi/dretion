# Stage 1: Compile Dart backend
FROM dart:stable AS server-builder
WORKDIR /app
COPY backend/pubspec.* ./
RUN dart pub get
COPY backend/ .
RUN dart compile exe bin/server.dart -o dretion-server

# Stage 2: Build Flutter Web frontend
FROM ghcr.io/cirruslabs/flutter:stable AS web-builder
WORKDIR /app
COPY frontend/pubspec.* ./
RUN flutter pub get
COPY frontend/ .
RUN flutter build web --release

# Stage 3: Minimal runtime image
FROM gcr.io/distroless/base-debian12
WORKDIR /app
COPY --from=server-builder /app/dretion-server .
COPY --from=web-builder /app/build/web ./public
EXPOSE 8080
CMD ["./dretion-server"]
