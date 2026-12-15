# blacksearch

A tool to search BlackArch Linux tools: it installs a `blacksearch` shell
alias backed by `pacman -Sgg | grep blackarch …`, giving access to over
2000 BlackArch packages for easy tool discovery.

## Features

- Access to over 2000 BlackArch tools.
- Easy tool discovery from the shell.
- Detects whether you run zsh or bash and installs the alias accordingly.

## Quick start

```bash
git clone https://github.com/nkitan/blacksearch
cd blacksearch
chmod +x scripts/blacksearch.sh
./scripts/blacksearch.sh
```

The script detects your shell, asks you to confirm, then appends a
`blacksearch` alias to your `.zshrc` or `.bashrc`. Restart your shell (or
source the rc file) to activate it.

Requires a BlackArch system (the alias queries the local `pacman` package
database).

## Usage

```bash
blacksearch QUERY
```

For example:

```bash
$ blacksearch nmap
<matching BlackArch tool names-scrolling output>
```

The alias expands to (roughly):

```bash
sudo pacman -Sgg | grep blackarch | cut -d' ' -f2 | sort -u | grep
```

so your `QUERY` becomes the final `grep` filter over the BlackArch package
list.

> It has bugs as of right now: effectively, after installing the alias you
> are able to grep anything out of the good ol' `sudo`'ed pacman output.
> Fixing that is the main priority. Contributions welcome — feel free to
> fork your very own custom search.

## Project structure

```
scripts/
└── blacksearch.sh   # Detects zsh/bash, appends the blacksearch alias to the rc file
```

Written by nkitan.

## Development

```bash
bash -n scripts/blacksearch.sh
./scripts/blacksearch.sh --help   # Usage; installs nothing
```

## License

MIT — see [LICENSE](LICENSE).
