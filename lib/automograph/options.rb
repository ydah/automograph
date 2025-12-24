# frozen_string_literal: true

module Automograph
  # Options for diagram rendering
  class Options
    # Display options
    attr_accessor :show_description    # Show state descriptions (e.g., LR items)
    attr_accessor :show_metadata       # Show metadata
    attr_accessor :highlight_accept    # Highlight accepting states
    attr_accessor :highlight_initial   # Highlight initial state

    # Layout
    attr_accessor :direction           # :LR, :TB, :RL, :BT

    # Filtering
    attr_accessor :state_filter        # Proc to filter states
    attr_accessor :max_states          # Maximum number of states to display

    # Style
    attr_accessor :theme               # :default, :dark, :minimal
    attr_accessor :title               # Diagram title

    def initialize
      @show_description = true
      @show_metadata = false
      @highlight_accept = true
      @highlight_initial = true
      @direction = :LR
      @theme = :default
      @state_filter = nil
      @max_states = nil
      @title = nil
    end

    # Create options from a hash
    #
    # @param hash [Hash] Option values
    # @return [Options] The created options
    def self.from_hash(hash)
      opts = new
      hash.each do |k, v|
        setter = "#{k}="
        opts.send(setter, v) if opts.respond_to?(setter)
      end
      opts
    end

    # Convert options to a hash
    #
    # @return [Hash] Hash representation
    def to_h
      {
        show_description: @show_description,
        show_metadata: @show_metadata,
        highlight_accept: @highlight_accept,
        highlight_initial: @highlight_initial,
        direction: @direction,
        state_filter: @state_filter,
        max_states: @max_states,
        theme: @theme,
        title: @title
      }
    end
  end
end
