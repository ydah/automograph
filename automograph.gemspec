# frozen_string_literal: true

require_relative "lib/automograph/version"

Gem::Specification.new do |spec|
  spec.name = "automograph"
  spec.version = Automograph::VERSION
  spec.authors = ["Yudai Takada"]
  spec.email = ["t.yudai92@gmail.com"]

  spec.summary = "Pure Ruby library for visualizing automata and state machines"
  spec.description = "Automograph is a generic automaton/state machine visualization library that supports multiple output formats including Mermaid, GraphViz DOT, PlantUML, and interactive HTML."
  spec.homepage = "https://github.com/ydah/automograph"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 2.5.0"

  spec.metadata["source_code_uri"] = "https://github.com/ydah/automograph"
  spec.metadata["changelog_uri"] = "https://github.com/ydah/automograph/blob/master/CHANGELOG.md"

  spec.files = Dir.glob(%w[
    lib/**/*.rb
    README.md
    LICENSE.txt
  ]).reject { |f| File.directory?(f) }

  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]
end
