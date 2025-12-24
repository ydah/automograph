# frozen_string_literal: true

require "spec_helper"

RSpec.describe Automograph do
  it "has a version number" do
    expect(Automograph::VERSION).not_to be nil
  end

  describe ".render" do
    let(:model) do
      m = Automograph::Model.new(name: "Test")
      m.add_state(0, label: "S0", initial: true)
      m.add_state(1, label: "S1")
      m.add_transition(from: 0, to: 1, label: "a")
      m.initial_state_id = 0
      m
    end

    it "renders to mermaid format" do
      output = Automograph.render(model, format: :mermaid)
      expect(output).to include("stateDiagram-v2")
    end

    it "renders to graphviz format" do
      output = Automograph.render(model, format: :graphviz)
      expect(output).to include("digraph")
    end

    it "renders to plantuml format" do
      output = Automograph.render(model, format: :plantuml)
      expect(output).to include("@startuml")
    end

    it "renders to html format" do
      output = Automograph.render(model, format: :html)
      expect(output).to include("<!DOCTYPE html>")
      expect(output).to include("mermaid")
    end

    it "raises error for unknown format" do
      expect {
        Automograph.render(model, format: :unknown)
      }.to raise_error(ArgumentError, /Unknown format/)
    end
  end

  describe ".render_to_file" do
    let(:model) do
      m = Automograph::Model.new(name: "Test")
      m.add_state(0, label: "S0")
      m
    end

    let(:temp_file) { "tmp_test_output.html" }

    after do
      File.delete(temp_file) if File.exist?(temp_file)
    end

    it "writes output to file" do
      Automograph.render_to_file(model, temp_file)
      expect(File.exist?(temp_file)).to be true
      content = File.read(temp_file)
      expect(content).to include("<!DOCTYPE html>")
    end

    it "auto-detects format from extension" do
      mmd_file = "tmp_test.mmd"
      Automograph.render_to_file(model, mmd_file)
      content = File.read(mmd_file)
      expect(content).to include("stateDiagram-v2")
      File.delete(mmd_file)
    end
  end
end
