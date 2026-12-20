# frozen_string_literal: true

require "minitest/autorun"
require "stringio"
require "egg_timer/cli"

class CLITest < Minitest::Test
  class TerminalInput
    def initialize(events, advance)
      @events = events.dup
      @advance = advance
    end

    def tty?
      true
    end

    def raw(intr:)
      raise "Interrupts must remain enabled" unless intr

      yield
    end

    def wait_readable(_timeout)
      elapsed, @key = @events.shift
      raise "Unexpected terminal input poll" unless elapsed

      @advance.call(elapsed)
      !@key.nil?
    end

    def getbyte
      @key.ord
    end
  end

  def setup
    @out = StringIO.new
    @err = StringIO.new
    @now = 0
  end

  def test_presets_text_and_json
    assert_equal 0, cli.run(["presets"])
    assert_includes @out.string, "6 minutes (360 s)"
    assert_includes @out.string, "8 minutes (480 s)"
    assert_includes @out.string, "11 minutes (660 s)"
    assert_includes @out.string, "Ice bath: 2 minutes (120 s)"

    @out.truncate(0)
    @out.rewind
    assert_equal 0, cli.run(%w[presets --json])
    data = JSON.parse(@out.string)
    assert_equal({ "soft" => 360, "medium" => 480, "hard" => 660 },
                 data.fetch("presets").transform_values { |preset| preset.fetch("seconds") })
    assert_equal 120, data.fetch("ice_bath_seconds")
  end

  def test_help_and_invalid_invocations
    assert_equal 0, cli.run(["--help"])
    assert_includes @out.string, "Usage: egg-timer-ruby"
    assert_equal 2, cli.run(["scrambled"])
    assert_includes @err.string, "invalid argument: scrambled"
    assert_equal 2, cli.run(%w[soft --json])
  end

  def test_non_interactive_cook_reports_completion_and_manual_next_step
    assert_equal 0, cli.run(%w[start medium --plain])
    assert_includes @out.string, "Medium (A jammy centre) | 08:00"
    assert_includes @out.string, "ALARM! Medium eggs are ready — move to ice water."
    assert_includes @out.string, "egg-timer-ruby cool"
    assert_equal 1, @out.string.count("\a")
  end

  def test_standalone_ice_bath_with_bell_disabled
    assert_equal 0, cli.run(%w[cool --no-bell])
    assert_includes @out.string, "2-min ice bath | 02:00"
    assert_includes @out.string, "ALARM! Ice bath complete — peel and enjoy."
    refute_includes @out.string, "\a"
  end

  def test_terminal_pause_resume_and_reset
    events = [[10, "p"], [100, "p"], [1, "r"], [0, "q"]]
    assert_equal 0, cli(events).run(["soft"])
    assert_includes @out.string, "05:50 [paused"
    assert_includes @out.string, "05:50 running"
    assert_equal 2, @out.string.scan("06:00 running").size
  end

  def test_terminal_interrupt_byte_exits_with_interrupt_status
    assert_equal 130, cli([[0, "\x03"]]).run(["soft"])
  end

  def test_terminal_alarm_repeats_until_acknowledged_then_waits_to_cool
    events = [[360, nil], [2, nil], [0, " "], [10, nil], [0, "c"], [120, nil], [0, "\r"]]
    assert_equal 0, cli(events).run(["soft"])
    assert_includes @out.string, "ALARM! Soft eggs are ready"
    assert_includes @out.string, "Cooked! Soft eggs are ready"
    assert_includes @out.string, "2-min ice bath | 02:00"
    assert_includes @out.string, "ALARM! Ice bath complete"
    assert_equal 3, @out.string.count("\a")
  end

  private

  def cli(events = nil)
    advance = ->(seconds) { @now += seconds }
    input = events ? TerminalInput.new(events, advance) : StringIO.new
    EggTimer::CLI.new(input: input, out: @out, err: @err, clock: -> { @now }, sleeper: advance)
  end
end
