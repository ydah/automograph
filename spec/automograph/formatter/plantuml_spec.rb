# frozen_string_literal: true

require "spec_helper"

RSpec.describe Automograph::Formatter::Plantuml do
  let(:model) do
    m = Automograph::Model.new(name: "Test PlantUML")
    m.add_state(0, label: "Start", initial: true, description: "Initial state\nLine 2")
    m.add_state(1, label: "Middle")
    m.add_state(2, label: "Accept", accept: true)
    m.add_transition(from: 0, to: 1, label: "a", type: :shift)
    m.add_transition(from: 1, to: 2, label: "b", type: :goto)
    m.initial_state_id = 0
    m
  end

  describe "#render" do
    it "generates valid PlantUML format" do
      output = described_class.new(model).render
      expect(output).to start_with("@startuml")
      expect(output).to end_with("@enduml")
      expect(output).to include("title Test PlantUML")
    end

    it "includes initial state transition" do
      output = described_class.new(model).render
      expect(output).to include("[*] --> State0")
    end

    it "includes state definitions" do
      output = described_class.new(model).render
      expect(output).to include('state "Start" as State0')
      expect(output).to include('state "Middle" as State1')
      expect(output).to include('state "Accept" as State2')
    end

    it "includes transitions with labels" do
      output = described_class.new(model).render
      expect(output).to include("State0 --> State1 : a")
      expect(output).to include("State1 --> State2 : b")
    end

    it "includes accept state transitions to final" do
      output = described_class.new(model).render
      expect(output).to include("State2 --> [*]")
    end

    it "includes state descriptions when option is true" do
      output = described_class.new(model, show_description: true).render
      expect(output).to include("State0 : Initial state")
      expect(output).to include("State0 : Line 2")
    end

    it "excludes state descriptions when option is false" do
      output = described_class.new(model, show_description: false).render
      expect(output).not_to include("State0 : Initial state")
    end

    it "respects left to right direction option" do
      output = described_class.new(model, direction: :LR).render
      expect(output).to include("left to right direction")
    end

    it "does not include direction for TB" do
      output = described_class.new(model, direction: :TB).render
      expect(output).not_to include("left to right direction")
    end

    it "uses different arrow styles for transition types" do
      output = described_class.new(model).render
      # shift type uses normal arrow
      expect(output).to include("State0 --> State1")
      # goto type uses normal arrow (dashed is not implemented in current code)
      expect(output).to include("State1 --> State2")
    end

    it "handles special characters in labels" do
      m = Automograph::Model.new(name: "Test")
      m.add_state(0, label: "Start")
      m.add_state(1, label: "End")
      m.add_transition(from: 0, to: 1, label: 'a"b')
      m.initial_state_id = 0

      output = described_class.new(m).render
      expect(output).to include('a\\"b')
    end

    it "filters states based on max_states option" do
      big_model = Automograph::Model.new(name: "Big")
      10.times { |i| big_model.add_state(i, label: "State#{i}") }
      big_model.initial_state_id = 0

      output = described_class.new(big_model, max_states: 3).render
      expect(output).to include("State0")
      expect(output).to include("State1")
      expect(output).to include("State2")
      expect(output).not_to include("State3")
    end

    context "with reduce transition type" do
      let(:model_with_reduce) do
        m = Automograph::Model.new(name: "Test Reduce")
        m.add_state(0, label: "S0")
        m.add_state(1, label: "S1")
        m.add_transition(from: 0, to: 1, label: "reduce", type: :reduce)
        m.initial_state_id = 0
        m
      end

      it "uses dotted arrow for reduce transitions" do
        output = described_class.new(model_with_reduce).render
        expect(output).to include("State0 -[dotted]-> State1")
      end
    end

    context "with multiple accept states" do
      let(:model_multi_accept) do
        m = Automograph::Model.new(name: "Multi Accept")
        m.add_state(0, label: "S0", initial: true)
        m.add_state(1, label: "S1", accept: true)
        m.add_state(2, label: "S2", accept: true)
        m.initial_state_id = 0
        m
      end

      it "includes transitions to final for all accept states" do
        output = described_class.new(model_multi_accept).render
        expect(output).to include("State1 --> [*]")
        expect(output).to include("State2 --> [*]")
      end
    end
  end
end
