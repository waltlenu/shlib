# The kv module is built on bash 4+ associative arrays. This hook makes the
# shared require_bash4 gate in the module test template skip these tests
# on bash 3 instead of failing.
module_setup() {
    require_bash4
}
