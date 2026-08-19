#!/bin/bash
# D benchmark
lang_name="D"
lang_cmd="gdc"
lang_type="compiled"

# Compare profile flags (gdc-style)
lang_compare_flags() {
    local profile="$1"
    case "$profile" in
        debug) echo "-O0 -g" ;;
        release) echo "-O2" ;;
        static) echo "-O2 -static" ;;
        stripped) echo "-O2 -s" ;;
    esac
}

# RAM benchmark — infinite loop
lang_prepare() {
    local ws="$1" flags="${2:--O2}"
    echo 'void main(){while(true){}}' >"$ws/loop.d"
    # shellcheck disable=SC2086
    gdc $flags "$ws/loop.d" -o "$ws/loop_d"
}

lang_write_runner() {
    local ws="$1"
    echo '#!/bin/bash' >"$ws/run.sh"
    echo "exec \"$ws/loop_d\"" >>"$ws/run.sh"
}

# Startup benchmark — immediate exit
lang_startup_prepare() {
    local ws="$1" flags="${2:--O2}"
    echo 'void main(){}' >"$ws/startup.d"
    # shellcheck disable=SC2086
    gdc $flags "$ws/startup.d" -o "$ws/startup_d"
}

lang_startup_runner() {
    local ws="$1"
    echo '#!/bin/bash' >"$ws/startup_run.sh"
    echo "exec \"$ws/startup_d\"" >>"$ws/startup_run.sh"
}
