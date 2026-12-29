function bgsc { # Start screen session in background if it doesn't exist
if screen -list | awk '{print $1}' | grep -q "$1$"; then
  echo "screen $1 already exists"
else
  screen -d -m -S $1
fi
}

function ialias { # If command you want to alias to exists, do it, else print an error
  (( $+commands[$2] )) && alias $1=$2
}

function ipath { # If directory exists, add it to path
  [ -d "$1" ] && export PATH="$PATH:$dir"
}

function = { # Simple Calculator
calc="${@//p/+}"
calc="${calc//x/*}"
bc -l <<<"scale=10;$calc"
}

cd() {
  # If given a file path, cd to its parent directory. ${1:h} is zsh's :h modifier
  # (borrowed from vi), which strips the trailing filename component — like dirname.
  if [[ $# -eq 1 && -f "$1" ]]; then
    builtin cd "${1:h}"
  else
    builtin cd "$@"
  fi
}

# Create a SOPS-encrypted Kubernetes Secret using the current directory's rules.
ksecret() {
  emulate -L zsh
  setopt pipefail noclobber

  if (( $# == 0 )) || [[ -z "$1" || "$1" == -* || "$1" == */* ]]; then
    print -u2 'Usage: ksecret <secret-name> [kubectl create secret generic options]'
    return 2
  fi

  local secret_name="$1" encrypted
  local output_file="${secret_name}.sops.yaml"
  shift
  if [[ -e "$output_file" || -L "$output_file" ]]; then
    print -u2 "File already exists: $output_file"
    return 1
  fi

  encrypted=$(command kubectl create secret generic "$secret_name" "$@" --dry-run=client -o yaml |
    command sops --encrypt --input-type yaml --output-type yaml --filename-override "$output_file" /dev/stdin) || return $?
  print -r -- "$encrypted" > "$output_file"
}
