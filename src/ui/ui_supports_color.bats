@test "shlib::ui_supports_color returns 1 when NO_COLOR is set" {
    run bash -c "NO_COLOR=1 source ./shlib.bash && shlib::ui_supports_color"
    [[ "$status" -eq 1 ]]
}

@test "shlib::ui_supports_color function exists and is callable" {
    run shlib::ui_supports_color
    # Either 0 or 1 is fine, we just check it doesn't error
    [[ "$status" -eq 0 || "$status" -eq 1 ]]
}

@test "shlib::ui_supports_color returns 1 when TERM is dumb" {
    run bash -c "TERM=dumb source ./shlib.bash && shlib::ui_supports_color"
    [[ "$status" -eq 1 ]]
}
