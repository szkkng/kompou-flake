# kompou-flake

An unofficial Nix flake for the [Kompou CLI](https://github.com/cocotone/kompou).

## Usage

### Run directly

```sh
nix run github:szkkng/kompou-flake -- --version
```

### Install into a profile

```sh
nix profile add github:szkkng/kompou-flake
```

### Add to your own flake

```nix
inputs.kompou.url = "github:szkkng/kompou-flake";
```

Use `kompou.packages.${system}.default` in your development shell.

## Supported platforms

| Platform | Architecture |
|----------|--------------|
| macOS    | aarch64 |
| Linux    | x86_64, aarch64 |
