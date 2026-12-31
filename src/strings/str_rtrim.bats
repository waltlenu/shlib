@test "shlib::str_rtrim preserves leading whitespace" {
    run shlib::str_rtrim "  hello"
    [[ "${output}" == "  hello" ]]
}

@test "shlib::str_rtrim removes trailing whitespace only" {
    run shlib::str_rtrim "  hello world  "
    [[ "${output}" == "  hello world" ]]
}

@test "shlib::str_rtrim with tabs only" {
    run shlib::str_rtrim $'hello\t\t'
    [[ "${output}" == "hello" ]]
}

@test "shlib::str_rtrim handles empty and whitespace-only input" {
    run shlib::str_rtrim ""
    [[ "${output}" == "" ]]
    run shlib::str_rtrim "   "
    [[ "${output}" == "" ]]
}

@test "shlib::str_rtrim prints literal -n string" {
    run shlib::str_rtrim "-n"
    [[ "${output}" == "-n" ]]
}
