T=$(printf '\t')
fact() { local o="$1" v; shift; for v in "$@"; do v=${v//$'\t'/ }; v=${v//$'\n'/ }; o="$o$T$v"; done; printf '%s\n' "$o"; }
