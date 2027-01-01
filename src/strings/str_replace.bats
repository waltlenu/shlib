@test "shlib::str_replace replaces all occurrences by default" {
    run shlib::str_replace "hello world world" "world" "bash"
    [[ "$output" == "hello bash bash" ]]
}

@test "shlib::str_replace replaces first occurrence only" {
    run shlib::str_replace "a,b,c" "," ";" "first"
    [[ "$output" == "a;b,c" ]]
}

@test "shlib::str_replace handles no match" {
    run shlib::str_replace "hello" "xyz" "abc"
    [[ "$output" == "hello" ]]
}

@test "shlib::str_replace handles empty replacement" {
    run shlib::str_replace "hello world" "world" ""
    [[ "$output" == "hello " ]]
}

@test "shlib::str_replace treats pattern literally" {
    run shlib::str_replace "a*b*c" "*" "X"
    [[ "$output" == "aXbXc" ]]
}

@test "shlib::str_replace handles special chars in pattern" {
    run shlib::str_replace "path/to/file" "/" "\\"
    [[ "$output" == "path\\to\\file" ]]
}
