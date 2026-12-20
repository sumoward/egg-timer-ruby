# frozen_string_literal: true

module EggTimer
  class Timer
    attr_reader :preset, :phase

    def initialize(preset = :soft, phase: :cook, clock: MONOTONIC_CLOCK, sleeper: Kernel.method(:sleep))
      @preset = preset.to_s.to_sym
      @cook_seconds = PRESETS.fetch(@preset) { raise ArgumentError, "Unknown preset: #{preset.inspect}" }
      raise ArgumentError, "Unknown phase: #{phase.inspect}" unless %i[cook cool].include?(phase)

      @initial_phase = phase
      @clock = clock
      @sleeper = sleeper
      reset
    end

    def start
      start_countdown if status == :idle
      self
    end

    def pause
      if @status == :running
        @remaining = remaining_seconds
        @status = :paused if @status == :running
      end
      self
    end

    def resume
      start_countdown if @status == :paused
      self
    end

    def reset
      @phase = @initial_phase
      @status = :idle
      @remaining = @phase == :cook ? @cook_seconds : ICE_BATH_SECONDS
      @alerting = false
      self
    end

    def start_ice_bath
      unless @phase == :cook && done?
        raise ArgumentError, "The ice bath can only start after cooking finishes"
      end

      @phase = :cool
      @remaining = ICE_BATH_SECONDS
      start_countdown
      self
    end

    def remaining_seconds
      return @remaining unless @status == :running

      seconds = @deadline - @clock.call
      return seconds if seconds.positive?

      @status = :done
      @alerting = true
      @remaining = 0
    end

    def formatted_remaining
      EggTimer.format_time(remaining_seconds)
    end

    def status
      remaining_seconds
      @status
    end

    def done?
      status == :done
    end

    def alerting?
      done? && @alerting
    end

    def acknowledge
      @alerting = false if done?
      self
    end

    def wait
      raise ArgumentError, "Start or resume the timer before waiting" unless %i[running done].include?(status)

      loop do
        seconds = remaining_seconds
        yield seconds if block_given?
        break if seconds.zero? || @status == :idle || @status == :paused

        seconds = remaining_seconds
        @sleeper.call([seconds, 1].min) if seconds.positive?
      end
      self
    end

    private

    def start_countdown
      @deadline = @clock.call + @remaining
      @status = :running
      @alerting = false
    end
  end
end
