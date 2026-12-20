# frozen_string_literal: true

require "minitest/autorun"
require "egg_timer"

class TimerTest < Minitest::Test
  def setup
    @now = 100.0
    @clock = -> { @now }
  end

  def test_presets_and_rounded_display
    assert_equal({ soft: 360, medium: 480, hard: 660 }, EggTimer::PRESETS)
    assert_equal 120, EggTimer::ICE_BATH_SECONDS
    assert_equal "08:00", EggTimer::Timer.new("medium", clock: @clock).start.formatted_remaining
    assert_equal "01:00", EggTimer.format_time(59.2)
    assert_equal "00:01", EggTimer.format_time(0.01)
    assert_equal "00:00", EggTimer.format_time(-1)
    assert_raises(ArgumentError) { EggTimer::Timer.new(:scrambled) }
    assert_raises(ArgumentError) { EggTimer::Timer.new(phase: :other) }
  end

  def test_wait_reconciles_sleep_and_callback_delays_against_the_deadline
    sleeper = ->(seconds) { @now += seconds + 74 }
    timer = EggTimer::Timer.new(:soft, clock: @clock, sleeper: sleeper).start
    samples = []
    timer.wait do |remaining|
      samples << remaining
      @now += 15
    end

    assert_equal [360, 270, 180, 90, 0], samples
    assert timer.done?
    assert timer.alerting?
  end

  def test_cooking_deadline_and_manually_started_ice_bath
    timer = EggTimer::Timer.new(:hard, clock: @clock)
    assert_raises(ArgumentError) { timer.start_ice_bath }
    assert_raises(ArgumentError) { timer.wait }
    timer.start
    @now += 300
    timer.start
    assert_equal 360, timer.remaining_seconds

    @now += 360
    timer.pause
    assert_equal :done, timer.status
    assert_equal :cook, timer.phase
    assert timer.alerting?
    timer.acknowledge
    refute timer.alerting?

    @now += 10
    timer.start_ice_bath
    assert_equal :cool, timer.phase
    assert_equal 120, timer.remaining_seconds
    assert_raises(ArgumentError) { timer.start_ice_bath }
    @now += 119.5
    assert_equal "00:01", timer.formatted_remaining
    @now += 0.5
    assert_equal "00:00", timer.formatted_remaining
    assert timer.done?
    assert timer.alerting?
    assert_raises(ArgumentError) { timer.start_ice_bath }
  end

  def test_pause_resume_and_reset
    timer = EggTimer::Timer.new(:soft, clock: @clock).start
    @now += 0.5
    timer.pause
    @now += 500
    assert_equal :paused, timer.status
    assert_equal 359.5, timer.remaining_seconds

    timer.resume
    @now += 1
    assert_equal 358.5, timer.remaining_seconds
    timer.reset
    assert_equal :idle, timer.status
    assert_equal 360, timer.remaining_seconds
  end
end
