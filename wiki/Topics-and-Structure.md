# Topics and Structure

`lib/egg_timer.rb` exports the preset constants, monotonic clock and library entry point. `lib/egg_timer/timer.rb` owns pause/resume, deadlines, alert state and the separate cooling phase. `EggTimer::Timer` accepts a clock and sleeper so tests can advance time deterministically.

`lib/egg_timer/cli.rb` parses subcommands and flags, renders output and handles raw input and terminal bells. `exe/egg-timer-ruby` launches it; the gemspec selects the library and executable for packaging. The `test/` suite separates timer logic, simulated terminal behavior and a PTY smoke test.
