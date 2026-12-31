@test "shlib::str_ltrim preserves trailing whitespace" {
    run shlib::str_ltrim "hello  "
    [[ "${output}" == "hello  " ]]
}

@test "shlib::str_ltrim removes leading whitespace only" {
    run shlib::str_ltrim "  hello world  "
    [[ "${output}" == "hello world  " ]]
}

@test "shlib::str_ltrim with tabs only" {
    run shlib::str_ltrim $'\t\thello'
    [[ "${output}" == "hello" ]]
}

@test "shlib::str_ltrim handles empty and whitespace-only input" {
    run shlib::str_ltrim ""
    [[ "${output}" == "" ]]
    run shlib::str_ltrim "   "
    [[ "${output}" == "" ]]
}

@test "shlib::str_ltrim prints literal -n string" {
    run shlib::str_ltrim "-n"
    [[ "${output}" == "-n" ]]
}
