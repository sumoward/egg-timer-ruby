# Egg, exactly — Ruby Library & CLI

[![CI](https://github.com/sumoward/egg-timer-ruby/actions/workflows/ci.yml/badge.svg)](https://github.com/sumoward/egg-timer-ruby/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-1f7a4c.svg)](LICENSE)

A Ruby library and terminal egg timer with no third-party runtime dependencies. Part of the **[Egg, exactly](https://sumoward.github.io/egg-timer-site/)** multi-platform collection.

## Consistent cooking times

| Style | Time | Seconds | Texture |
| --- | --- | --- | --- |
| Soft | 6 minutes | 360 | Runny & golden |
| Medium | 8 minutes | 480 | A jammy centre |
| Hard | 11 minutes | 660 | Firm all the way |

Lower **large, fridge-cold eggs into already-boiling water** at a gentle boil. When the timer rings, move the eggs to ice water and start the **2-minute (120 s) ice bath**.

## Install from the repo

Requires Ruby 3.1 or newer. The gem is not published to RubyGems.

```sh
git clone https://github.com/sumoward/egg-timer-ruby.git
cd egg-timer-ruby
gem build egg-timer-ruby.gemspec
gem install --local ./egg-timer-ruby-0.1.0.gem
```

To use it in a Bundler-managed project, add this to your Gemfile and run `bundle install`:

```ruby
gem "egg-timer-ruby", git: "https://github.com/sumoward/egg-timer-ruby.git", require: "egg_timer"
```

## CLI usage

```sh
egg-timer-ruby soft
egg-timer-ruby medium
egg-timer-ruby hard
egg-timer-ruby presets
egg-timer-ruby presets --json
egg-timer-ruby cool           # Start a standalone 2-minute ice bath
```

`egg-timer-ruby start soft` is equivalent to `egg-timer-ruby soft`. Use `--no-bell` to silence the terminal bell or `--plain` to print updates on separate lines.

- **p** — pause or resume the countdown (the eggs keep cooking).
- **r** — restart the timer from its initial phase.
- **Space / Enter** — stop the repeating terminal bell. After the ice bath, this also exits.
- **c** — start the ice bath once cooking finishes.
- **q** — quit. Progress isn't saved between runs.

The bell depends on your terminal's settings. The completion message stays on screen until you act. With non-interactive input, the program reports completion, rings once, and exits; run `egg-timer-ruby cool` when the eggs are in ice water.

## Ruby library API

```ruby
require "egg_timer"

timer = EggTimer::Timer.new(:medium).start
puts timer.formatted_remaining # 08:00
timer.wait
puts "Move the eggs to ice water, then press Enter"
$stdin.gets
timer.start_ice_bath.wait
puts "Ice bath complete — peel and enjoy."
```

`EggTimer::PRESETS` maps preset symbols to seconds, and `EggTimer::ICE_BATH_SECONDS` is `120`. The timer is based on a monotonic deadline, not the number of elapsed ticks. `remaining_seconds` returns the time left, and `wait` optionally yields it as the countdown runs. For tests, pass `clock:` (a callable returning seconds) and `sleeper:` (a callable taking seconds).

## Development

```sh
bundle install
bundle exec rake test
gem build egg-timer-ruby.gemspec
```

MIT licensed — see [LICENSE](LICENSE).
