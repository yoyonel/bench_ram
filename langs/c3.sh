#!/bin/bash
# C3 benchmark
lang_name="C3"
lang_cmd="c3c"
lang_type="compiled"

# Compare profile flags (c3c-style)
lang_compare_flags() {
    local profile="$1"
    case "$profile" in
        debug) echo "-O0 -g" ;;
        release) echo "-O2" ;;
        static) echo "-O2 -z -static" ;;
        stripped) echo "-O2 -z -s" ;;
    esac
}

# RAM benchmark — infinite loop
lang_prepare() {
    local ws="$1" flags="${2:--O2}"
    cat >"$ws/loop.c3" <<'EOF'
module main;

fn void main() {
    while (true) {
        asm("pause");
    }
}
EOF
    # shellcheck disable=SC2086
    (cd "$ws" && c3c compile $flags loop.c3 -o loop_c3 >/dev/null 2>&1)
}

lang_write_runner() {
    local ws="$1"
    echo '#!/bin/bash' >"$ws/run.sh"
    echo "exec \"$ws/loop_c3\"" >>"$ws/run.sh"
}

# Startup benchmark — immediate exit
lang_startup_prepare() {
    local ws="$1" flags="${2:--O2}"
    cat >"$ws/startup.c3" <<'EOF'
module main;

fn void main() {}
EOF
    # shellcheck disable=SC2086
    (cd "$ws" && c3c compile $flags startup.c3 -o startup_c3 >/dev/null 2>&1)
}

lang_startup_runner() {
    local ws="$1"
    echo '#!/bin/bash' >"$ws/startup_run.sh"
    echo "exec \"$ws/startup_c3\"" >>"$ws/startup_run.sh"
}
