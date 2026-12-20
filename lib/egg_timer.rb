# frozen_string_literal: true

require_relative "egg_timer/version"
require_relative "egg_timer/timer"

module EggTimer
  PRESETS = { soft: 360, medium: 480, hard: 660 }.freeze
  ICE_BATH_SECONDS = 120
  MONOTONIC_CLOCK = -> { Process.clock_gettime(Process::CLOCK_MONOTONIC) }

  def self.format_time(seconds)
    minutes, seconds = [seconds, 0].max.ceil.divmod(60)
    format("%02d:%02d", minutes, seconds)
  end
end
