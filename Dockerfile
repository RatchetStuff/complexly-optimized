# Build necessary packages
FROM docker.io/library/golang:alpine AS go-builder
RUN go install github.com/packwiz/packwiz@latest

# Setup environment
FROM docker.io/library/alpine:edge
COPY --from=go-builder /go/bin/packwiz /usr/local/bin/packwiz
RUN apk add --no-cache bash bat eza fish git just micro ripgrep starship tmux zsh

# Init config
RUN mkdir --parents /root/.config/fish

# Init starship
RUN printf 'eval "$(starship init bash)"' >> /root/.bashrc \
  && printf 'eval "$(starship init zsh)"' >> /root/.zshrc \
  && printf 'starship init fish | source' >> /root/.config/fish/config.fish

# Finalize environment
WORKDIR /root/source
CMD ["bash"]
