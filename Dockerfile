FROM rust:1-bookworm as builder

WORKDIR /usr/src/app

COPY Cargo.toml Cargo.lock ./
RUN mkdir src benches && \
    echo "fn main() {}" > src/main.rs && \
    echo "fn main() {}" > benches/routing.rs && \
    cargo build --release && \
    rm src/main.rs benches/routing.rs

COPY src ./src
RUN touch src/main.rs && \
    mkdir -p benches && \
    echo "fn main() {}" > benches/routing.rs && \
    cargo build --release

FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y ca-certificates && rm -rf /var/lib/apt/lists/*

COPY --from=builder /usr/src/app/target/release/ccm /usr/local/bin/ccm

EXPOSE 13456

ENTRYPOINT ["ccm", "start"]
