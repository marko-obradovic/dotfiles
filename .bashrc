alias dev='~/dotfiles/scripts/load-tmux-env.sh'

export EDITOR=nvim
export VISUAL=nvim

set -o vi

# Setting environment variables for C++ vcpkg - VCPKG_ROOT needs to not have a trailing slash
export VCPKG_ROOT="/home/kovski/vcpkg"
PATH="$VCPKG_ROOT:$PATH"

alias logisim="env _JAVA_AWT_WM_NONREPARENTING=1 java -jar /home/kovski/logisim-evolution-5.1.0-all.jar & disown"

eval "$(zoxide init bash)"
