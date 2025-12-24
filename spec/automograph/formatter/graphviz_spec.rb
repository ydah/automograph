# frozen_string_literal: true

require "spec_helper"

RSpec.describe Automograph::Formatter::Graphviz do
  let(:model) do
    m = Automograph::Model.new(name: "Test Graph")
    m.add_state(0, label: "Start", initial: true)
    m.add_state(1, label: "Accept", accept: true)
    m.add_transition(from: 0, to: 1, label: "a")
    m.initial_state_id = 0
    m
  end

  describe "#render" do
    it "generates valid DOT format" do
      output = described_class.new(model).render
      expect(output).to include("digraph Test_Graph")
      expect(output).to include("rankdir=LR")
      expect(output).to include("__start__ [shape=point")
      expect(output).to include("__start__ -> State0")
    end

    it "includes state definitions" do
      output = described_class.new(model).render
      expect(output).to include("State0 [")
      expect(output).to include("State1 [")
    end

    it "includes transitions" do
      output = described_class.new(model).render
      expect(output).to include('State0 -> State1 [label="a"')
    end

    it "marks accept states" do
      output = described_class.new(model).render
      expect(output).to include("__accept_1__")
      expect(output).to include("State1 -> __accept_1__")
    end

    it "highlights initial state with penwidth" do
      output = described_class.new(model, highlight_initial: true).render
      expect(output).to include("penwidth=2")
    end
  end
end
