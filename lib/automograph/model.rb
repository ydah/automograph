# frozen_string_literal: true

require "json"

module Automograph
  # Represents a generic automaton/state machine model
  class Model
    attr_reader :name, :states, :transitions, :metadata
    attr_accessor :initial_state_id

    def initialize(name: "Automaton")
      @name = name
      @states = {}          # id => State
      @transitions = []     # Array<Transition>
      @metadata = {}
      @initial_state_id = nil
    end

    # Add a state to the model
    #
    # @param id [Integer] State identifier
    # @param label [String] Display label for the state
    # @param description [String, nil] Optional description (e.g., LR items)
    # @param accept [Boolean] Whether this is an accepting state
    # @param initial [Boolean] Whether this is the initial state
    # @param metadata [Hash] Additional metadata
    # @return [State] The created state
    def add_state(id, label: nil, description: nil, accept: false, initial: false, metadata: {})
      @states[id] = State.new(
        id: id,
        label: label,
        description: description,
        accept: accept,
        initial: initial,
        metadata: metadata
      )
    end

    # Add a transition between states
    #
    # @param from [Integer] Source state ID
    # @param to [Integer] Target state ID
    # @param label [String] Transition label (e.g., symbol name)
    # @param type [Symbol, nil] Transition type (:shift, :goto, :reduce, etc.)
    # @param metadata [Hash] Additional metadata
    # @return [Transition] The created transition
    def add_transition(from:, to:, label:, type: nil, metadata: {})
      transition = Transition.new(
        from: from,
        to: to,
        label: label,
        type: type,
        metadata: metadata
      )
      @transitions << transition
      transition
    end

    # Get the initial state
    #
    # @return [State, nil] The initial state
    def initial_state
      @states[@initial_state_id]
    end

    # Get all accepting states
    #
    # @return [Array<State>] Array of accepting states
    def accept_states
      @states.values.select(&:accept?)
    end

    # Create a model from a hash
    #
    # @param hash [Hash] Hash representation of the model
    # @return [Model] The created model
    def self.from_hash(hash)
      model = new(name: hash[:name] || hash["name"] || "Automaton")

      (hash[:states] || hash["states"] || []).each do |s|
        id = s[:id] || s["id"]
        model.add_state(
          id,
          label: s[:label] || s["label"],
          description: s[:description] || s["description"],
          accept: s[:accept] || s["accept"] || false,
          initial: s[:initial] || s["initial"] || false,
          metadata: s[:metadata] || s["metadata"] || {}
        )
        model.initial_state_id = id if s[:initial] || s["initial"]
      end

      (hash[:transitions] || hash["transitions"] || []).each do |t|
        model.add_transition(
          from: t[:from] || t["from"],
          to: t[:to] || t["to"],
          label: t[:label] || t["label"],
          type: (t[:type] || t["type"])&.to_sym,
          metadata: t[:metadata] || t["metadata"] || {}
        )
      end

      model
    end

    # Create a model from JSON
    #
    # @param json_string [String] JSON representation
    # @return [Model] The created model
    def self.from_json(json_string)
      from_hash(JSON.parse(json_string, symbolize_names: true))
    end

    # Convert the model to a hash
    #
    # @return [Hash] Hash representation
    def to_hash
      {
        name: @name,
        states: @states.values.map(&:to_hash),
        transitions: @transitions.map(&:to_hash),
        metadata: @metadata
      }
    end

    # Convert the model to JSON
    #
    # @return [String] JSON representation
    def to_json(*_args)
      JSON.pretty_generate(to_hash)
    end
  end

  # Represents a state in the automaton
  class State
    attr_reader :id, :label, :description, :metadata
    attr_accessor :accept, :initial

    def initialize(id:, label: nil, description: nil, accept: false, initial: false, metadata: {})
      @id = id
      @label = label || "State #{id}"
      @description = description
      @accept = accept
      @initial = initial
      @metadata = metadata || {}
    end

    # Check if this is an accepting state
    #
    # @return [Boolean]
    def accept?
      @accept
    end

    # Check if this is the initial state
    #
    # @return [Boolean]
    def initial?
      @initial
    end

    # Convert the state to a hash
    #
    # @return [Hash]
    def to_hash
      {
        id: @id,
        label: @label,
        description: @description,
        accept: @accept,
        initial: @initial,
        metadata: @metadata
      }
    end
  end

  # Represents a transition between states
  class Transition
    attr_reader :from, :to, :label, :type, :metadata

    def initialize(from:, to:, label:, type: nil, metadata: {})
      @from = from
      @to = to
      @label = label
      @type = type  # :shift, :goto, :reduce, nil (generic)
      @metadata = metadata || {}
    end

    # Convert the transition to a hash
    #
    # @return [Hash]
    def to_hash
      {
        from: @from,
        to: @to,
        label: @label,
        type: @type,
        metadata: @metadata
      }
    end
  end
end
