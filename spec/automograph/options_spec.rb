# frozen_string_literal: true

require "spec_helper"

RSpec.describe Automograph::Options do
  describe "#initialize" do
    it "creates options with default values" do
      opts = described_class.new
      expect(opts.show_description).to be true
      expect(opts.show_metadata).to be false
      expect(opts.highlight_accept).to be true
      expect(opts.highlight_initial).to be true
      expect(opts.direction).to eq(:LR)
      expect(opts.theme).to eq(:default)
      expect(opts.state_filter).to be_nil
      expect(opts.max_states).to be_nil
      expect(opts.title).to be_nil
    end
  end

  describe ".from_hash" do
    it "creates options from a hash" do
      opts = described_class.from_hash(
        show_description: false,
        direction: :TB,
        theme: :dark,
        title: "My Diagram"
      )
      expect(opts.show_description).to be false
      expect(opts.direction).to eq(:TB)
      expect(opts.theme).to eq(:dark)
      expect(opts.title).to eq("My Diagram")
    end

    it "ignores unknown keys" do
      opts = described_class.from_hash(unknown_key: "value")
      expect(opts).to be_a(described_class)
    end

    it "accepts max_states option" do
      opts = described_class.from_hash(max_states: 10)
      expect(opts.max_states).to eq(10)
    end

    it "accepts state_filter proc" do
      filter = ->(state) { state.id > 5 }
      opts = described_class.from_hash(state_filter: filter)
      expect(opts.state_filter).to eq(filter)
    end
  end

  describe "#to_h" do
    it "converts options to a hash" do
      opts = described_class.new
      opts.show_description = false
      opts.direction = :TB
      opts.title = "Test"

      hash = opts.to_h
      expect(hash[:show_description]).to be false
      expect(hash[:direction]).to eq(:TB)
      expect(hash[:title]).to eq("Test")
    end

    it "includes all option attributes" do
      hash = described_class.new.to_h
      expect(hash.keys).to contain_exactly(
        :show_description,
        :show_metadata,
        :highlight_accept,
        :highlight_initial,
        :direction,
        :state_filter,
        :max_states,
        :theme,
        :title
      )
    end
  end

  describe "attribute accessors" do
    let(:opts) { described_class.new }

    it "allows setting show_description" do
      opts.show_description = false
      expect(opts.show_description).to be false
    end

    it "allows setting show_metadata" do
      opts.show_metadata = true
      expect(opts.show_metadata).to be true
    end

    it "allows setting highlight_accept" do
      opts.highlight_accept = false
      expect(opts.highlight_accept).to be false
    end

    it "allows setting highlight_initial" do
      opts.highlight_initial = false
      expect(opts.highlight_initial).to be false
    end

    it "allows setting direction" do
      opts.direction = :TB
      expect(opts.direction).to eq(:TB)
    end

    it "allows setting theme" do
      opts.theme = :dark
      expect(opts.theme).to eq(:dark)
    end

    it "allows setting state_filter" do
      filter = ->(s) { s.id < 10 }
      opts.state_filter = filter
      expect(opts.state_filter).to eq(filter)
    end

    it "allows setting max_states" do
      opts.max_states = 20
      expect(opts.max_states).to eq(20)
    end

    it "allows setting title" do
      opts.title = "Custom Title"
      expect(opts.title).to eq("Custom Title")
    end
  end
end
