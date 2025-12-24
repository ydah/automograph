# frozen_string_literal: true

module Automograph
  module Formatter
    # Registry for formatters
    @formatters = {}

    # Register a formatter
    #
    # @param name [Symbol] Formatter name
    # @param klass [Class] Formatter class
    def self.register(name, klass)
      @formatters[name.to_sym] = klass
    end

    # Get a formatter by name
    #
    # @param name [Symbol] Formatter name
    # @return [Class] Formatter class
    # @raise [ArgumentError] If formatter not found
    def self.for(name)
      @formatters[name.to_sym] or raise ArgumentError, "Unknown format: #{name}. Available formats: #{@formatters.keys.join(', ')}"
    end

    # Base class for all formatters
    class Base
      attr_reader :model, :options

      def initialize(model, **options)
        @model = model
        @options = Options.from_hash(options)
      end

      # Render the model to a string
      #
      # @return [String] Rendered output
      # @raise [NotImplementedError] Must be implemented by subclasses
      def render
        raise NotImplementedError, "#{self.class}#render must be implemented"
      end

      protected

      # Get filtered states based on options
      #
      # @return [Array<State>] Filtered states
      def filtered_states
        states = @model.states.values
        states = states.select(&@options.state_filter) if @options.state_filter
        states = states.first(@options.max_states) if @options.max_states
        states
      end

      # Get filtered transitions based on filtered states
      #
      # @return [Array<Transition>] Filtered transitions
      def filtered_transitions
        state_ids = filtered_states.map(&:id)
        @model.transitions.select { |t| state_ids.include?(t.from) && state_ids.include?(t.to) }
      end

      # Escape special characters in labels
      #
      # @param text [String] Text to escape
      # @return [String] Escaped text
      def escape_label(text)
        text.to_s.gsub('"', '\\"').gsub("\n", "\\n")
      end
    end
  end
end
