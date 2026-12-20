# frozen_string_literal: true

require "io/console"
require "io/wait"
require "json"
require "optparse"
require_relative "../egg_timer"

module EggTimer
  class CLI
    TEXTURES = { soft: "Runny & golden", medium: "A jammy centre", hard: "Firm all the way" }.freeze
    ASSUMPTIONS = "Large, fridge-cold eggs lowered into already-boiling water at a gentle boil, " \
                  "followed by a user-started 2-minute ice bath."

    def initialize(input: $stdin, out: $stdout, err: $stderr,
                   clock: MONOTONIC_CLOCK, sleeper: Kernel.method(:sleep))
      @input = input
      @out = out
      @err = err
      @clock = clock
      @sleeper = sleeper
    end

    def run(args)
      args = args.dup
      options = { bell: true, plain: false, json: false, help: false }
      parser = option_parser(options)
      parser.parse!(args)
      if options[:help] || args.empty?
        @out.puts parser
        return 0
      end

      return print_presets(options[:json]) if args == ["presets"]

      raise OptionParser::InvalidOption, "--json is only supported with presets" if options[:json]

      preset, phase = parse_command(args)
      timer = Timer.new(preset, phase: phase, clock: @clock, sleeper: @sleeper).start
      run_countdown(timer, options)
      0
    rescue OptionParser::ParseError => e
      @err.puts "egg-timer-ruby: #{e.message}", parser
      2
    rescue Interrupt
      130
    end

    private

    def option_parser(options)
      OptionParser.new do |parser|
        parser.banner = "Usage: egg-timer-ruby [options] <soft|medium|hard|start PRESET|cool|presets>"
        parser.on("--plain", "Print countdown updates on separate lines") { options[:plain] = true }
        parser.on("--no-bell", "Disable the terminal bell") { options[:bell] = false }
        parser.on("--json", "Show presets as JSON") { options[:json] = true }
        parser.on("-h", "--help", "Show this help") { options[:help] = true }
      end
    end

    def parse_command(args)
      return [:soft, :cool] if args == ["cool"]

      preset = args.last.to_sym
      if (args.length == 1 || (args.length == 2 && args.first == "start")) && PRESETS.key?(preset)
        return [preset, :cook]
      end

      raise OptionParser::InvalidArgument, args.join(" ")
    end

    def print_presets(json)
      presets = PRESETS.to_h do |preset, seconds|
        [preset, { label: preset.capitalize, minutes: seconds / 60, seconds: seconds, texture: TEXTURES.fetch(preset) }]
      end

      if json
        @out.puts JSON.pretty_generate(assumptions: ASSUMPTIONS, ice_bath_seconds: ICE_BATH_SECONDS, presets: presets)
      else
        @out.puts "Egg, exactly — Cooking Presets", "", ASSUMPTIONS, ""
        presets.each_value do |preset|
          @out.puts format("%<label>-8s %<minutes>2d minutes (%<seconds>d s) — %<texture>s", preset)
        end
        @out.puts "", "Ice bath: 2 minutes (#{ICE_BATH_SECONDS} s) — started manually after cooking finishes."
      end
      0
    end

    def run_countdown(timer, options)
      redraw = @out.tty? && !options[:plain]
      if @input.tty?
        @out.puts "Controls: [p] pause/resume  [r] reset  [c] 2-min ice bath  [Space/Enter] stop alarm  [q] quit"
        @input.raw(intr: true) { interactive_countdown(timer, redraw, options[:bell]) }
      else
        last_line = nil
        timer.wait do |seconds|
          line = render_timer(timer, seconds)
          write_line(line, redraw) if line != last_line
          last_line = line
        end
        write_line(completion_message(timer, interactive: false), redraw)
        ring_bell if options[:bell]
      end
    ensure
      @out.puts if redraw
    end

    def interactive_countdown(timer, redraw, bell)
      last_line = next_bell = nil
      loop do
        line = timer.done? ? completion_message(timer, interactive: true) : render_timer(timer, timer.remaining_seconds)
        write_line(line, redraw) if line != last_line
        last_line = line

        if timer.alerting? && bell
          now = @clock.call
          if !next_bell || now >= next_bell
            ring_bell
            next_bell = now + 2
          end
        end

        next unless @input.wait_readable(0.2)

        key = @input.getbyte
        break if key.nil? || handle_key(key, timer) == :quit

        next_bell = nil unless timer.alerting?
      end
    end

    def handle_key(key, timer)
      case key.chr.downcase
      when "p"
        timer.status == :paused ? timer.resume : timer.pause
      when "r"
        timer.reset.start
      when "c"
        timer.start_ice_bath if timer.phase == :cook && timer.done?
      when " ", "\r", "\n"
        return unless timer.alerting?

        timer.acknowledge
        :quit if timer.phase == :cool
      when "q"
        :quit
      when "\x03"
        raise Interrupt
      end
    end

    def render_timer(timer, seconds)
      phase = timer.phase == :cool ? "2-min ice bath" : "#{timer.preset.capitalize} (#{TEXTURES.fetch(timer.preset)})"
      state = timer.status == :paused ? "[paused — pausing pauses the timer, not the cooking]" : "running"
      "Egg, exactly — #{phase} | #{EggTimer.format_time(seconds)} #{state}"
    end

    def completion_message(timer, interactive:)
      if timer.phase == :cool
        controls = " [Space/Enter: stop alarm]" if interactive
        return "ALARM! Ice bath complete — peel and enjoy.#{controls}"
      end

      if timer.alerting?
        hint = if interactive
                 "[Space/Enter: stop alarm | c: start 2-min ice bath]"
               else
                 "Run `egg-timer-ruby cool` to start the 2-min ice bath."
               end
        "ALARM! #{timer.preset.capitalize} eggs are ready — move to ice water. #{hint}"
      else
        "Cooked! #{timer.preset.capitalize} eggs are ready. Move to ice water and press c for the 2-min ice bath."
      end
    end

    def write_line(line, redraw)
      redraw ? @out.write("\r\e[2K#{line}") : @out.puts(line)
      @out.flush
    end

    def ring_bell
      @out.write("\a")
      @out.flush
    end
  end
end
