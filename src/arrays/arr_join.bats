@test "shlib::arr_join joins with default space separator" {
    local -a arr=(a b c)
    run shlib::arr_join arr
    [[ "$output" == "a b c" ]]
}

@test "shlib::arr_join joins with custom separator" {
    local -a arr=(a b c)
    run shlib::arr_join arr ","
    [[ "$output" == "a,b,c" ]]
}

@test "shlib::arr_join handles single element" {
    local -a arr=(hello)
    run shlib::arr_join arr ","
    [[ "$output" == "hello" ]]
}

@test "shlib::arr_join handles empty array" {
    local -a arr=()
    run shlib::arr_join arr ","
    [[ "$output" == "" ]]
}

@test "shlib::arr_join handles elements with spaces" {
    local -a arr=("hello world" "foo bar")
    run shlib::arr_join arr " | "
    [[ "$output" == "hello world | foo bar" ]]
}

@test "shlib::arr_join handles empty separator" {
    local -a arr=(a b c)
    run shlib::arr_join arr ""
    [[ "$output" == "abc" ]]
}

@test "shlib::arr_join handles multi-char separator" {
    local -a arr=(a b c)
    run shlib::arr_join arr "::"
    [[ "$output" == "a::b::c" ]]
}
