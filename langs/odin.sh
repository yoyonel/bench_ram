#!/bin/bash
# Odin benchmark
lang_name="Odin"
lang_cmd="odin"
lang_type="compiled"

# Compare profile flags (odin-style)
lang_compare_flags() {
    local profile="$1"
    case "$profile" in
        debug) echo "-debug -o:none" ;;
        release) echo "-o:speed" ;;
        static) echo "-o:speed -extra-linker-flags:-static" ;;
        stripped) echo "-o:speed -extra-linker-flags:-s" ;;
    esac
}

# RAM benchmark — infinite loop
lang_prepare() {
    local ws="$1" flags="${2:--o:speed}"
    cat >"$ws/loop.odin" <<'EOF'
package main

main :: proc() {
    for {}
}
EOF
    # shellcheck disable=SC2086
    odin build "$ws/loop.odin" -file -out:"$ws/loop_odin" $flags >/dev/null 2>&1
}

lang_write_runner() {
    local ws="$1"
    echo '#!/bin/bash' >"$ws/run.sh"
    echo "exec \"$ws/loop_odin\"" >>"$ws/run.sh"
}

# Startup benchmark — immediate exit
lang_startup_prepare() {
    local ws="$1" flags="${2:--o:speed}"
    cat >"$ws/startup.odin" <<'EOF'
package main

main :: proc() {}
EOF
    # shellcheck disable=SC2086
    odin build "$ws/startup.odin" -file -out:"$ws/startup_odin" $flags >/dev/null 2>&1
}

lang_startup_runner() {
    local ws="$1"
    echo '#!/bin/bash' >"$ws/startup_run.sh"
    echo "exec \"$ws/startup_odin\"" >>"$ws/startup_run.sh"
}
