# Shell Slop
AI slop, directly in your shell. Because thinking and typing commands yourself is apparently too much to ask.

Shell Slop is a minimal reimplementaion of [ShellOracle](https://github.com/djcopley/ShellOracle), which despite doing little more than sending a prompt to an API and printing the response, somehow required Python, pip/pipx, a virtual environment, and half a dozen libraries with their own requirements and supply chain risks.

Shell Slop does the same thing in ~30 lines of shell script. It requires curl and jq. You already have and trust both. No installer that scatters dotfiles in your home directory and pollutes your shell rc.

## Setup
Put shellslop somewhere in your `$PATH`

```sh
cp shellslop.sh ~/.local/bin/shellslop
```

Set three environment variables and source the widget for your shell.

### bash (~/.bashrc)
```sh
_shellslop() {
    local cmd
    cmd=$(
        SHELLSLOP_API_URL="https://api.openai.com/v1" \
        SHELLSLOP_API_KEY="sk-..." \
        SHELLSLOP_MODEL="gpt-4o-mini" \
        shellslop) || return
    READLINE_LINE="$cmd"
    READLINE_POINT=${#cmd}
}
bind -x '"\C-f": _shellslop'
```

### zsh (~/.zshrc)
```sh
_shellslop() {
    BUFFER=$(
        SHELLSLOP_API_URL="https://api.openai.com/v1" \
        SHELLSLOP_API_KEY="sk-..." \
        SHELLSLOP_MODEL="gpt-4o-mini" \
        SHELLSLOP_PROMPT="$LBUFFER" \
        shellslop
    ) || return
    CURSOR=$#BUFFER
    zle reset-prompt

}

zle -N _shellslop
bindkey '^F' _shellslop
```

Replace the `SHELLSLOP_API_KEY` assignment with something sensible like getting it from a secret manager.

## Usage
Press `Ctrl+F` and describe what you want. The command appears in your prompt. You can review it before running it, which is more than most people do.

## Requirements
- `curl` — sends the request
- `jq` — builds and parses JSON

Just two tools that have been around longer than the AI companies.
