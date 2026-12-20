# AI Lessons Learned — Egg, exactly — Ruby

## Raw input does not always raise an interrupt

[Devin Review on PR #1](https://github.com/sumoward/egg-timer-ruby/pull/1) found that some Windows consoles can deliver Ctrl+C as a byte instead of an interrupt. The agent routed the raw `0x03` input through the same interrupt handler so the executable exits with status 130. The new simulated terminal regression checked that path; it was not a Windows console run.

## Test the timer and the terminal separately

The timer's injected clock and sleeper verified late ticks, pause precision and a manually started bath without waiting for a real cook. The Linux PTY test checked that single-key controls work through the executable, and all five Ruby versions passed test and gem smoke checks on Ubuntu. Neither check verified terminal bell audibility, macOS/Windows interaction, or an uninterrupted full-duration cook and bath.
