# bf-interpreter-asm

A bf (Brainfuck) interpreter written in assembly.

## Clone it

```bash
git clone https://github.com/xiaoli-white/bf-interpreter-asm.git
cd bf-interpreter-asm
```

## Prepare Environment

**Important**: This project only supports x86_64 Linux.

If you are using `devenv`, you can run `devenv shell` to enter the development shell.

If you are using `nix` with `flakes`, you can run `nix develop` to enter the development shell.

Otherwise, you should manually install `make`, `nasm` and `binutils` (for `ld`).

```bash
sudo apt install make nasm binutils  # Debian/Ubuntu
sudo dnf install make nasm binutils  # Fedora/CentOS/Red Hat
sudo pacman -S make nasm binutils    # Arch Linux
```

## Build it

Run the command below:

```bash
make
```

## Run it

```bash
./build/bf <your-code-file>
```

## License

[MIT License](LICENSE)
