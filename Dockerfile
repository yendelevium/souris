FROM rust:1.88.0-alpine3.20 AS builder

# create a new empty shell project
RUN USER=root cargo new souris
WORKDIR /souris

# copy the dependency manifests into the container.
COPY ./Cargo.lock ./Cargo.lock
COPY ./Cargo.toml ./Cargo.toml

# this is a key step for caching. it downloads and compiles all the project dependencies based on the Cargo.toml file.
# since the actual source code hasn't been copied yet, this layer will be cached and only re-run if your dependencies change.
RUN cargo build --release

# remove the placeholder hello-world project created by cargo new
RUN rm src/*.rs

# copy your source tree
COPY ./src ./src

# build for release
RUN rm ./target/release/deps/souris*
RUN cargo build --release

# our final base
FROM rust:1.88.0-alpine3.20

# copy the build artifact from the build stage
COPY --from=builder /souris/target/release/souris .

# run the binary
CMD ["./souris"]


# References
# https://dev.to/rogertorres/first-steps-with-docker-rust-30oi
# Speed -> https://depot.dev/blog/rust-dockerfile-best-practices