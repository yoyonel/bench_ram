#!/bin/bash
# Mojo benchmark
lang_name="Mojo"
lang_cmd="mojo"
lang_type="compiled"

# RAM benchmark — infinite loop
lang_prepare() {
    local ws="$1" flags="${2:-}"
    cat >"$ws/loop.mojo" <<'EOF'
def main():
    while True:
        pass
EOF
    # shellcheck disable=SC2086
    (cd "$ws" && mojo build $flags loop.mojo -o loop_mojo >/dev/null 2>&1)
}

lang_write_runner() {
    local ws="$1"
    echo '#!/bin/bash' >"$ws/run.sh"
    echo "exec \"$ws/loop_mojo\"" >>"$ws/run.sh"
}

# Startup benchmark — immediate exit
lang_startup_prepare() {
    local ws="$1" flags="${2:-}"
    cat >"$ws/startup.mojo" <<'EOF'
def main():
    pass
EOF
    # shellcheck disable=SC2086
    (cd "$ws" && mojo build $flags startup.mojo -o startup_mojo >/dev/null 2>&1)
}

lang_startup_runner() {
    local ws="$1"
    echo '#!/bin/bash' >"$ws/startup_run.sh"
    echo "exec \"$ws/startup_mojo\"" >>"$ws/startup_run.sh"
}
