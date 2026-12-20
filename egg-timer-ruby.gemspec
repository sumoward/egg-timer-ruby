# frozen_string_literal: true

require_relative "lib/egg_timer/version"

source = "https://github.com/sumoward/egg-timer-ruby"

Gem::Specification.new do |spec|
  spec.name = "egg-timer-ruby"
  spec.version = EggTimer::VERSION
  spec.authors = ["Brian Ward"]
  spec.summary = "Egg, exactly — a Ruby egg timer and terminal countdown"
  spec.description = "A Ruby library and command-line timer for soft, medium, and hard eggs, followed by a two-minute ice bath."
  spec.homepage = source
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1"
  spec.metadata = {
    "source_code_uri" => source,
    "bug_tracker_uri" => "#{source}/issues",
    "documentation_uri" => "#{source}#readme",
    "rubygems_mfa_required" => "true"
  }

  spec.files = Dir["lib/**/*.rb", "exe/egg-timer-ruby", "README.md", "LICENSE"].sort
  spec.bindir = "exe"
  spec.executables = ["egg-timer-ruby"]
  spec.require_paths = ["lib"]
end
