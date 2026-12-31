# Record a shlib demo. Run with: mise run vhs
# Requires VHS (charmbracelet/vhs) installed locally.
# Pacing lives in examples/demo.bash (blank lines + sleeps between groups).

Output tmp/demo.mp4

Set Shell bash
Set Width 1200
Set Height 700
Set FontSize 16
Set Theme "Builtin Dark"
Set Padding 20

Type "bash examples/demo.bash"
Enter
# Must outlast the demo runtime (~95s with its built-in pauses).
Sleep 110s
