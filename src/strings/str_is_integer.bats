@test "shlib::str_is_integer accepts positive integer" {
    shlib::str_is_integer "42"
}

@test "shlib::str_is_integer accepts negative integer" {
    shlib::str_is_integer "-42"
}

@test "shlib::str_is_integer accepts zero" {
    shlib::str_is_integer "0"
}

@test "shlib::str_is_integer rejects float" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::str_is_integer "3.14"
}

@test "shlib::str_is_integer rejects string with letters" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::str_is_integer "42abc"
}

@test "shlib::str_is_integer rejects empty string" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::str_is_integer ""
}

@test "shlib::str_is_integer rejects string with spaces" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::str_is_integer " 42"
}

@test "shlib::str_is_integer accepts integer with leading zeros" {
    shlib::str_is_integer "007"
}

@test "shlib::str_is_integer rejects plus sign" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::str_is_integer "+42"
}

@test "shlib::str_is_integer rejects just minus sign" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::str_is_integer "-"
}
