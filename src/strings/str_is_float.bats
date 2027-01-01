@test "shlib::str_is_float accepts float with decimal" {
    shlib::str_is_float "3.14"
}

@test "shlib::str_is_float accepts negative float" {
    shlib::str_is_float "-3.14"
}

@test "shlib::str_is_float accepts integer" {
    shlib::str_is_float "42"
}

@test "shlib::str_is_float accepts negative integer" {
    shlib::str_is_float "-42"
}

@test "shlib::str_is_float accepts float starting with dot" {
    shlib::str_is_float ".5"
}

@test "shlib::str_is_float accepts negative float starting with dot" {
    shlib::str_is_float "-.5"
}

@test "shlib::str_is_float rejects string with letters" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::str_is_float "3.14abc"
}

@test "shlib::str_is_float rejects empty string" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::str_is_float ""
}

@test "shlib::str_is_float rejects just a dot" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::str_is_float "."
}

@test "shlib::str_is_float rejects string with spaces" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::str_is_float " 3.14"
}

@test "shlib::str_is_float rejects trailing dot" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::str_is_float "42."
}

@test "shlib::str_is_float rejects just minus sign" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::str_is_float "-"
}

@test "shlib::str_is_float rejects just minus dot" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::str_is_float "-."
}
