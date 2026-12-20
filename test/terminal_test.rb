# frozen_string_literal: true

require "minitest/autorun"
require "rbconfig"
require "timeout"

begin
  require "pty"
rescue LoadError
  # Not all Ruby platforms provide PTY.
end

class TerminalTest < Minitest::Test
  def test_executable_accepts_single_key_controls_in_a_terminal
    skip "PTY is unavailable" unless defined?(PTY)

    root = File.expand_path("..", __dir__)
    PTY.spawn(RbConfig.ruby, "-I#{root}/lib", "#{root}/exe/egg-timer-ruby", "soft", "--plain", "--no-bell") do |out, input, pid|
      Timeout.timeout(5) do
        read_until(out, "running\r\n")
        input.write("p")
        read_until(out, "[paused")
        input.write("p")
        read_until(out, "running\r\n")
        input.write("q")
        assert Process.wait2(pid).last.success?
      end
    ensure
      begin
        Process.kill("KILL", pid) if Process.waitpid(pid, Process::WNOHANG).nil?
        Process.waitpid(pid)
      rescue Errno::ESRCH, Errno::ECHILD
        nil
      end
    end
  end

  private

  def read_until(out, fragment)
    output = +""
    output << out.readpartial(4096) until output.include?(fragment)
  rescue EOFError, Errno::EIO
    flunk "Expected #{fragment.inspect} from the terminal; got #{output.inspect}"
  end
end
