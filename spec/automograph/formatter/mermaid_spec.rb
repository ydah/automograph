# frozen_string_literal: true

require "spec_helper"

RSpec.describe Automograph::Formatter::Mermaid do
  let(:model) do
    m = Automograph::Model.new(name: "Test Automaton")
    m.add_state(0, label: "Start", initial: true, description: "Initial state")
    m.add_state(1, label: "Middle")
    m.add_state(2, label: "Accept", accept: true)
    m.add_transition(from: 0, to: 1, label: "a")
    m.add_transition(from: 1, to: 2, label: "b")
    m.initial_state_id = 0
    m
  end

  describe "#render" do
    it "generates valid Mermaid stateDiagram-v2" do
      output = described_class.new(model).render
      expect(output).to include("stateDiagram-v2")
      expect(output).to include("direction LR")
      expect(output).to include("[*] --> State0")
      expect(output).to include("State0: Start")
      expect(output).to include("State2: Accept ✓")
      expect(output).to include("State2 --> [*]")
    end

    it "includes state descriptions" do
      output = described_class.new(model, show_description: true).render
      expect(output).to include("note right of State0")
      expect(output).to include("Initial state")
    end

    it "excludes descriptions when option is false" do
      output = described_class.new(model, show_description: false).render
      expect(output).not_to include("note right of")
    end

    it "includes transitions" do
      output = described_class.new(model).render
      expect(output).to include("State0 --> State1 : a")
      expect(output).to include("State1 --> State2 : b")
    end

    it "respects direction option" do
      output = described_class.new(model, direction: :TB).render
      expect(output).to include("direction TB")
    end
  end
end
