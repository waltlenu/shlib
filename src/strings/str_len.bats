@test "shlib::str_len counts bytes in C locale" {
    # Bash ${#var} is locale-dependent: bytes in C locale, characters otherwise
    local LC_ALL=C
    run shlib::str_len "héllo"
    [[ "${output}" == "6" ]]
}

@test "shlib::str_len counts characters in UTF-8 locale" {
    local utf8_locale
    utf8_locale=$(locale -a | grep -i 'utf' | head -1)
    [[ -n "$utf8_locale" ]] || skip "no UTF-8 locale available"
    # In a UTF-8 locale bash counts characters, not bytes
    local LC_ALL="$utf8_locale"
    run shlib::str_len "héllo"
    [[ "${output}" == "5" ]]
}

@test "shlib::str_len counts spaces" {
    run shlib::str_len "hello world"
    [[ "${output}" == "11" ]]
}

@test "shlib::str_len returns 0 for empty string" {
    run shlib::str_len ""
    [[ "${output}" == "0" ]]
}

@test "shlib::str_len returns correct length" {
    run shlib::str_len "hello"
    [[ "${output}" == "5" ]]
}
