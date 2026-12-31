# Shared test helpers for the msg module. tmpl/module.bats.gotmpl
# concatenates src/msg/*.bats in glob order into tests/msg.bats, and this
# fragment sorts first ("_" < "m"), so helpers must live here rather than
# in a function's own .bats file.
check_timestamp_prefix() {
    local output="$1"
    [[ "$output" =~ ^\[[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}[+-][0-9]{2}:[0-9]{2}\] ]]
}
