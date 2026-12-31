@test "shlib::str_padleft does not truncate longer strings" {
    run shlib::str_padleft "hello" 3 "0"
    [[ "${output}" == "hello" ]]
}

@test "shlib::str_padleft pads with default space" {
    run shlib::str_padleft "hi" 5
    [[ "${output}" == "   hi" ]]
}

@test "shlib::str_padleft pads with zeros" {
    run shlib::str_padleft "42" 5 "0"
    [[ "${output}" == "00042" ]]
}

@test "shlib::str_padleft with exact length string returns unchanged" {
    run shlib::str_padleft "hello" 5 "0"
    [[ "${output}" == "hello" ]]
}

@test "shlib::str_padleft with multi-character pad string" {
    run shlib::str_padleft "x" 5 "ab"
    # With multi-char pad, each iteration adds the whole string
    [[ "${#output}" -ge 5 ]]
    [[ "${output}" == *"x" ]]
}

@test "shlib::str_padleft multi-character pad fits exact length" {
    run shlib::str_padleft "x" 4 "ab"
    [[ "${output}" == "abax" ]]
    [[ "${#output}" -eq 4 ]]
}

@test "shlib::str_padleft with leading-zero length" {
    run shlib::str_padleft "42" 05 "0"
    [[ "${output}" == "00042" ]]
}

@test "shlib::str_padleft rejects invalid length" {
    run shlib::str_padleft "42" abc "0"
    [[ "$status" -eq 1 ]]
}

@test "shlib::str_padleft prints literal -n string" {
    run shlib::str_padleft "-n" 1
    [[ "${output}" == "-n" ]]
}
