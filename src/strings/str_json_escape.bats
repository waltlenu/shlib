@test "shlib::str_json_escape escapes double quotes" {
    run shlib::str_json_escape 'say "hello"'
    [[ "$output" == 'say \"hello\"' ]]
}

@test "shlib::str_json_escape escapes backslash" {
    run shlib::str_json_escape 'path\to\file'
    [[ "$output" == 'path\\to\\file' ]]
}

@test "shlib::str_json_escape escapes newline" {
    run shlib::str_json_escape $'line1\nline2'
    [[ "$output" == 'line1\nline2' ]]
}

@test "shlib::str_json_escape escapes tab" {
    run shlib::str_json_escape $'col1\tcol2'
    [[ "$output" == 'col1\tcol2' ]]
}

@test "shlib::str_json_escape escapes carriage return" {
    run shlib::str_json_escape $'line1\rline2'
    [[ "$output" == 'line1\rline2' ]]
}

@test "shlib::str_json_escape escapes backspace" {
    run shlib::str_json_escape $'a\bb'
    [[ "$output" == 'a\bb' ]]
}

@test "shlib::str_json_escape escapes form feed" {
    run shlib::str_json_escape $'a\fb'
    [[ "$output" == 'a\fb' ]]
}

@test "shlib::str_json_escape handles empty string" {
    run shlib::str_json_escape ""
    [[ "$output" == "" ]]
}

@test "shlib::str_json_escape leaves normal text unchanged" {
    run shlib::str_json_escape "hello world"
    [[ "$output" == "hello world" ]]
}

@test "shlib::str_json_escape escapes multiple special chars" {
    run shlib::str_json_escape $'a"b\\c\nd'
    [[ "$output" == 'a\"b\\c\nd' ]]
}
