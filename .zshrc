# If you come from bash you might have to change your $PATH.
export PATH=$HOME/.fzf/bin:$HOME/bin:/usr/local/bin:$PATH

export PATH="$HOME/.local/share/nvim/mason/bin:$PATH"

# ZK notes
export ZK_NOTEBOOK_DIR=/home/ducky/Private/notes/zk
export PATH="$HOME/local/bin/zk:$PATH"

# Elixir
export PATH=$HOME//usr/lib/erlang/erts-15.2.7.1/bin:$PATH
export PATH=$HOME//usr/bin:$PATH

# Postman
export PATH="$HOME/.local/bin:$PATH"


# FlyCtl
export FLYCTL_INSTALL="/home/ducky/.fly"
export PATH="$FLYCTL_INSTALL/bin:$PATH"

#NVM
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

# Go
export GOROOT=/usr/local/go
export GOPATH=$HOME/go  
export PATH=$PATH:/usr/local/go/bin:$GOPATH/bin

# Pnpm
export PNPM_HOME="/home/ducky/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac

# Oh My Zsh
export ZSH="$HOME/.oh-my-zsh"
plugins=(git zsh-autosuggestions zsh-syntax-highlighting web-search)
source $ZSH/oh-my-zsh.sh

# Starship
eval "$(starship init zsh)"
export STARSHIP_CONFIG=$HOME/.config/starship/starship.toml

# Zoxide
eval "$(zoxide init zsh)"
search_with_zoxdie() {
    if [ -z "$1" ]; then
        file="$(fdfind --type f -I -H -E .git -E .git-crypt | fzf-tmux -p -w 80% -h 60% --preview='batcat --style=plain --color=always {}')"
        [ -n "$file" ] && nvim "$file"
    else
        lines=$(zoxide query -l | xargs -I {} fdfind --type f -I -H -E .git -E .git-crypt "$1" {} | fzf --no-sort)
        line_count="$(echo "$lines" | wc -l | xargs)"
        if [ -n "$lines" ] && [ "$line_count" -eq 1 ]; then
            file="$lines"
            nvim "$file"
        elif [ -n "$lines" ]; then
            file=$(echo "$lines" | fzf-tmux -p --query="$1" -w 80% -h 60% --preview='batcat --style=plain --color=always {}')
            [ -n "$file" ] && nvim "$file"
        else
            echo "No matches found." >&2
        fi
    fi
}

# FZF
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
export FZF_DEFAULT_COMMAND="fdfind --hidden --strip-cwd-prefix --exclude .git"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fdfind --type=d --hidden --strip-cwd-prefix --exclude .git"
export FZF_DEFAULT_OPTS="--height 50% --layout=reverse --border --color=hl:#2dd4bf"
export FZF_TMUX_OPTS=" -p80%,70%"
export FZF_CTRL_T_OPTS="--preview 'batcat -n --color=always --line-range :500 {}'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --color=always {} | head -200'"
_fzf_compgen_path() { fdfind --hidden --exclude .git . "$1"; }
_fzf_compgen_dir() { fdfind --type=d --hidden --exclude .git . "$1"; }
_fzf_comprun() {
    local command=$1
    shift
    case "$command" in
        cd) fzf --preview 'eza --tree --color=always {} | head -200' "$@" ;;
        export|unset) fzf --preview "eval 'echo $'{}" "$@" ;;
        ssh) fzf --preview 'dig {}' "$@" ;;
        *) fzf --preview "batcat -n --color=always --line-range :500 {}" "$@" ;;
    esac
}

list_oldfiles() {
    local files=($(nvim -u NONE --headless +'lua io.write(table.concat(vim.v.oldfiles, "\n") .. "\n")' +qa | grep -v '\[.*' | fzf --multi --preview 'batcat --style=numbers --color=always --line-range=:500 {}' --preview-window=right:50%:wrap --height=65% --layout=reverse))
    [[ ${#files[@]} -gt 0 ]] && nvim "${files[@]}"
}

export LANG=en_US.UTF-8

# Aliases
 # Go #
alias goair='make watch'
alias gorun='make run'
alias gobuild='make build'
alias goclean='make clean'
alias gotest='make all'


alias c="clear"
alias e="exit"
alias v="nvim"
alias t="tmux"
alias tn="(){tmux new -s $1}"
alias f="fzf"
alias fman="compgen -c | fzf | xargs man"
alias ls="eza --color=always --long --icons=always --no-user"
alias ga="git add ."
alias gs="git status --short"
alias gc='git commit -m'
alias gl="git log --all --graph --pretty=format:'%C(magenta)%h %C(white)%an %ar%C(auto)%d%n%s%n'"
alias lg="lazygit"
alias nlof="list_oldfiles"
alias nzo="search_with_zoxdie"

alias py="python3"
alias pym="poetry run src/manage.py"
alias pydev="poetry run src/manage.py runserver"
alias pyenvactivate="source ~/.config/commands/python-env.sh"
alias pyenv="python3 -m venv .venv && source .venv/bin/activate"
alias coremigrate="docker compose run --rm web ./manage.py makemigrations && docker compose run --rm web ./manage.py migrate"

alias dc="docker-compose"
alias dcu="docker-compose up -d"
alias help="~/.config/commands/help.sh"
alias nr="npm run"
alias nrs="npm run start"
alias nrd="npm run dev"

# Elixir
alias phoenix="mix phx.server"

# C / CPP
alias cpp='exe=$(basename "$PWD") && cmake -S . -B build && cmake --build build && ./build/$exe --use-colour yes'
alias cmakebuild='cmake -S . -B build'

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# bun completions
[ -s "/home/ducky/.bun/_bun" ] && source "/home/ducky/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# pnpm
export PNPM_HOME="/home/ducky/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end
