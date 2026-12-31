_header shlib::cmd_exists
_show shlib::cmd_exists git
if shlib::cmd_exists git; then
    shlib::msg_cinfo "git is installed"
else
    shlib::msg_cwarn "git is not installed"
fi
_show shlib::cmd_exists nonexistent_cmd
if ! shlib::cmd_exists nonexistent_cmd; then
    shlib::msg_cwarn "nonexistent_cmd not found (expected)"
fi
