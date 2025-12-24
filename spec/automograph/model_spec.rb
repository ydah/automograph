# frozen_string_literal: true

require "spec_helper"

RSpec.describe Automograph::Model do
  describe "#initialize" do
    it "creates a model with a name" do
      model = Automograph::Model.new(name: "Test Automaton")
      expect(model.name).to eq("Test Automaton")
    end

    it "creates a model with default name" do
      model = Automograph::Model.new
      expect(model.name).to eq("Automaton")
    end
  end

  describe "#add_state" do
    let(:model) { Automograph::Model.new }

    it "adds a state to the model" do
      state = model.add_state(0, label: "Start", initial: true)
      expect(model.states[0]).to eq(state)
      expect(state.label).to eq("Start")
      expect(state.initial?).to be true
    end

    it "adds an accepting state" do
      state = model.add_state(1, label: "Accept", accept: true)
      expect(state.accept?).to be true
    end
  end

  describe "#add_transition" do
    let(:model) { Automograph::Model.new }

    before do
      model.add_state(0, label: "Start")
      model.add_state(1, label: "End")
    end

    it "adds a transition between states" do
      transition = model.add_transition(from: 0, to: 1, label: "a")
      expect(model.transitions).to include(transition)
      expect(transition.from).to eq(0)
      expect(transition.to).to eq(1)
      expect(transition.label).to eq("a")
    end

    it "adds a transition with type" do
      transition = model.add_transition(from: 0, to: 1, label: "A", type: :shift)
      expect(transition.type).to eq(:shift)
    end
  end

  describe "#initial_state" do
    let(:model) { Automograph::Model.new }

    it "returns the initial state" do
      model.add_state(0, label: "Start", initial: true)
      model.initial_state_id = 0
      expect(model.initial_state.label).to eq("Start")
    end
  end

  describe "#accept_states" do
    let(:model) { Automograph::Model.new }

    it "returns all accepting states" do
      model.add_state(0, label: "Start")
      model.add_state(1, label: "Accept1", accept: true)
      model.add_state(2, label: "Accept2", accept: true)
      
      accept_states = model.accept_states
      expect(accept_states.size).to eq(2)
      expect(accept_states.map(&:label)).to contain_exactly("Accept1", "Accept2")
    end
  end

  describe ".from_hash" do
    let(:hash) do
      {
        name: "Simple DFA",
        states: [
          { id: 0, label: "State 0", initial: true, description: "Start" },
          { id: 1, label: "State 1", accept: true }
        ],
        transitions: [
          { from: 0, to: 1, label: "a", type: "shift" }
        ]
      }
    end

    it "creates a model from a hash" do
      model = Automograph::Model.from_hash(hash)
      expect(model.name).to eq("Simple DFA")
      expect(model.states.size).to eq(2)
      expect(model.transitions.size).to eq(1)
      expect(model.initial_state_id).to eq(0)
    end
  end

  describe ".from_json" do
    let(:json) do
      '{"name":"Test","states":[{"id":0,"label":"S0","initial":true}],"transitions":[]}'
    end

    it "creates a model from JSON" do
      model = Automograph::Model.from_json(json)
      expect(model.name).to eq("Test")
      expect(model.states.size).to eq(1)
    end
  end

  describe "#to_hash" do
    let(:model) do
      m = Automograph::Model.new(name: "Test")
      m.add_state(0, label: "Start", initial: true)
      m.add_state(1, label: "End", accept: true)
      m.add_transition(from: 0, to: 1, label: "a")
      m.initial_state_id = 0
      m
    end

    it "converts the model to a hash" do
      hash = model.to_hash
      expect(hash[:name]).to eq("Test")
      expect(hash[:states].size).to eq(2)
      expect(hash[:transitions].size).to eq(1)
    end
  end

  describe "#to_json" do
    let(:model) do
      m = Automograph::Model.new(name: "JSON Test")
      m.add_state(0, label: "S0")
      m
    end

    it "converts the model to JSON string" do
      json = model.to_json
      expect(json).to be_a(String)
      parsed = JSON.parse(json)
      expect(parsed["name"]).to eq("JSON Test")
      expect(parsed["states"].size).to eq(1)
    end
  end

  describe "#metadata" do
    let(:model) { Automograph::Model.new }

    it "can store custom metadata" do
      model.metadata[:custom_key] = "custom_value"
      expect(model.metadata[:custom_key]).to eq("custom_value")
    end
  end
end

RSpec.describe Automograph::State do
  describe "#initialize" do
    it "creates a state with all attributes" do
      state = described_class.new(
        id: 5,
        label: "Custom Label",
        description: "Custom Description",
        accept: true,
        initial: true,
        metadata: { key: "value" }
      )

      expect(state.id).to eq(5)
      expect(state.label).to eq("Custom Label")
      expect(state.description).to eq("Custom Description")
      expect(state.accept).to be true
      expect(state.initial).to be true
      expect(state.metadata).to eq({ key: "value" })
    end

    it "generates default label from id when not provided" do
      state = described_class.new(id: 42)
      expect(state.label).to eq("State 42")
    end

    it "initializes with default values" do
      state = described_class.new(id: 1)
      expect(state.accept).to be false
      expect(state.initial).to be false
      expect(state.metadata).to eq({})
    end

    it "handles nil metadata" do
      state = described_class.new(id: 1, metadata: nil)
      expect(state.metadata).to eq({})
    end
  end

  describe "#accept?" do
    it "returns true for accepting state" do
      state = described_class.new(id: 1, accept: true)
      expect(state.accept?).to be true
    end

    it "returns false for non-accepting state" do
      state = described_class.new(id: 1, accept: false)
      expect(state.accept?).to be false
    end
  end

  describe "#initial?" do
    it "returns true for initial state" do
      state = described_class.new(id: 1, initial: true)
      expect(state.initial?).to be true
    end

    it "returns false for non-initial state" do
      state = described_class.new(id: 1, initial: false)
      expect(state.initial?).to be false
    end
  end

  describe "#to_hash" do
    it "converts state to hash with all attributes" do
      state = described_class.new(
        id: 10,
        label: "Test State",
        description: "Test Description",
        accept: true,
        initial: true,
        metadata: { custom: "data" }
      )

      hash = state.to_hash
      expect(hash[:id]).to eq(10)
      expect(hash[:label]).to eq("Test State")
      expect(hash[:description]).to eq("Test Description")
      expect(hash[:accept]).to be true
      expect(hash[:initial]).to be true
      expect(hash[:metadata]).to eq({ custom: "data" })
    end

    it "includes nil description" do
      state = described_class.new(id: 1, label: "S1")
      hash = state.to_hash
      expect(hash[:description]).to be_nil
    end
  end

  describe "attribute setters" do
    let(:state) { described_class.new(id: 1) }

    it "allows setting accept attribute" do
      state.accept = true
      expect(state.accept?).to be true
    end

    it "allows setting initial attribute" do
      state.initial = true
      expect(state.initial?).to be true
    end
  end
end

RSpec.describe Automograph::Transition do
  describe "#initialize" do
    it "creates a transition with all attributes" do
      transition = described_class.new(
        from: 0,
        to: 1,
        label: "symbol",
        type: :shift,
        metadata: { info: "data" }
      )

      expect(transition.from).to eq(0)
      expect(transition.to).to eq(1)
      expect(transition.label).to eq("symbol")
      expect(transition.type).to eq(:shift)
      expect(transition.metadata).to eq({ info: "data" })
    end

    it "initializes with minimal attributes" do
      transition = described_class.new(from: 5, to: 10, label: "a")
      expect(transition.from).to eq(5)
      expect(transition.to).to eq(10)
      expect(transition.label).to eq("a")
      expect(transition.type).to be_nil
      expect(transition.metadata).to eq({})
    end

    it "handles nil metadata" do
      transition = described_class.new(from: 0, to: 1, label: "x", metadata: nil)
      expect(transition.metadata).to eq({})
    end
  end

  describe "#to_hash" do
    it "converts transition to hash with all attributes" do
      transition = described_class.new(
        from: 1,
        to: 2,
        label: "input",
        type: :goto,
        metadata: { style: "dashed" }
      )

      hash = transition.to_hash
      expect(hash[:from]).to eq(1)
      expect(hash[:to]).to eq(2)
      expect(hash[:label]).to eq("input")
      expect(hash[:type]).to eq(:goto)
      expect(hash[:metadata]).to eq({ style: "dashed" })
    end

    it "includes nil type" do
      transition = described_class.new(from: 0, to: 1, label: "a")
      hash = transition.to_hash
      expect(hash[:type]).to be_nil
    end
  end

  describe "transition types" do
    it "supports shift type" do
      transition = described_class.new(from: 0, to: 1, label: "a", type: :shift)
      expect(transition.type).to eq(:shift)
    end

    it "supports goto type" do
      transition = described_class.new(from: 0, to: 1, label: "A", type: :goto)
      expect(transition.type).to eq(:goto)
    end

    it "supports reduce type" do
      transition = described_class.new(from: 0, to: 1, label: "R1", type: :reduce)
      expect(transition.type).to eq(:reduce)
    end

    it "supports nil type for generic transitions" do
      transition = described_class.new(from: 0, to: 1, label: "a", type: nil)
      expect(transition.type).to be_nil
    end
  end
end
