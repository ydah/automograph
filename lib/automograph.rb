# frozen_string_literal: true

require_relative "automograph/version"
require_relative "automograph/model"
require_relative "automograph/options"
require_relative "automograph/formatter/base"
require_relative "automograph/formatter/mermaid"
require_relative "automograph/formatter/html"
require_relative "automograph/formatter/graphviz"
require_relative "automograph/formatter/plantuml"

# Automograph is a generic automaton/state machine visualization library
module Automograph
  class Error < StandardError; end

  # Render a model to a string
  #
  # @param model [Automograph::Model] The automaton model
  # @param format [Symbol] Output format (:html, :mermaid, :graphviz, :plantuml)
  # @param options [Hash] Rendering options
  # @return [String] Rendered output
  def self.render(model, format: :html, **options)
    formatter = Formatter.for(format)
    formatter.new(model, **options).render
  end

  # Render a model to a file
  #
  # @param model [Automograph::Model] The automaton model
  # @param path [String] Output file path
  # @param format [Symbol, nil] Output format (auto-detected from extension if nil)
  # @param options [Hash] Rendering options
  # @return [String] The output file path
  def self.render_to_file(model, path, format: nil, **options)
    format ||= detect_format(path)
    output = render(model, format: format, **options)
    File.write(path, output)
    path
  end

  # Detect format from file extension
  #
  # @param path [String] File path
  # @return [Symbol] Detected format
  # @api private
  def self.detect_format(path)
    case File.extname(path).downcase
    when ".html", ".htm" then :html
    when ".dot", ".gv" then :graphviz
    when ".puml", ".plantuml" then :plantuml
    when ".mmd", ".mermaid" then :mermaid
    else :html
    end
  end
  private_class_method :detect_format
end
