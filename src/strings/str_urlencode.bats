@test "shlib::str_urlencode encodes space" {
    run shlib::str_urlencode "hello world"
    [[ "$output" == "hello%20world" ]]
}

@test "shlib::str_urlencode encodes ampersand" {
    run shlib::str_urlencode "a&b"
    [[ "$output" == "a%26b" ]]
}

@test "shlib::str_urlencode encodes equals" {
    run shlib::str_urlencode "a=b"
    [[ "$output" == "a%3Db" ]]
}

@test "shlib::str_urlencode leaves alphanumerics unchanged" {
    run shlib::str_urlencode "abcXYZ123"
    [[ "$output" == "abcXYZ123" ]]
}

@test "shlib::str_urlencode leaves unreserved chars unchanged" {
    run shlib::str_urlencode "a.b-c_d~e"
    [[ "$output" == "a.b-c_d~e" ]]
}

@test "shlib::str_urlencode encodes special chars" {
    run shlib::str_urlencode "!@#$%^&*()"
    [[ "$output" == "%21%40%23%24%25%5E%26%2A%28%29" ]]
}

@test "shlib::str_urlencode handles empty string" {
    run shlib::str_urlencode ""
    [[ "$output" == "" ]]
}

@test "shlib::str_urlencode encodes slash" {
    run shlib::str_urlencode "path/to/file"
    [[ "$output" == "path%2Fto%2Ffile" ]]
}

@test "shlib::str_urlencode encodes colon" {
    run shlib::str_urlencode "http://example.com"
    [[ "$output" == "http%3A%2F%2Fexample.com" ]]
}

@test "shlib::str_urlencode encodes UTF-8 multi-byte characters" {
    # é in UTF-8 is bytes 0xC3 0xA9
    run shlib::str_urlencode "café"
    [[ "$output" == "caf%C3%A9" ]]
}

@test "shlib::str_urlencode encodes CJK characters" {
    # 中 in UTF-8 is bytes 0xE4 0xB8 0xAD
    run shlib::str_urlencode "中"
    [[ "$output" == "%E4%B8%AD" ]]
}
