# Testing

`bundle exec rake test` exercises deadline reconciliation with a simulated clock, pause/resume, separate ice-bath start, the CLI and a real PTY path for single-key input. CI runs the suite on Ubuntu with Ruby 3.1, 3.2, 3.3, 3.4 and 4.0, builds and installs the gem, then runs `egg-timer-ruby presets`.

[PR #1](https://github.com/sumoward/egg-timer-ruby/pull/1) did not verify a complete wall-clock cook and bath, audible bell output, or terminal behavior on Windows or macOS.
