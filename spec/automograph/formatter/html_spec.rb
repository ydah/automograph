# frozen_string_literal: true

require "spec_helper"

RSpec.describe Automograph::Formatter::Html do
  let(:model) do
    m = Automograph::Model.new(name: "Test HTML Diagram")
    m.add_state(0, label: "Start", initial: true, description: "Initial state")
    m.add_state(1, label: "Middle")
    m.add_state(2, label: "Accept", accept: true, description: "Final state")
    m.add_transition(from: 0, to: 1, label: "a")
    m.add_transition(from: 1, to: 2, label: "b")
    m.initial_state_id = 0
    m
  end

  describe "#render" do
    it "generates valid HTML document" do
      output = described_class.new(model).render
      expect(output).to include("<!DOCTYPE html>")
      expect(output).to include("<html lang=\"en\">")
      expect(output).to include("</html>")
    end

    it "includes the model name in title and header" do
      output = described_class.new(model).render
      expect(output).to include("<title>Test HTML Diagram</title>")
      expect(output).to include("<h1>Test HTML Diagram</h1>")
    end

    it "includes statistics in header" do
      output = described_class.new(model).render
      expect(output).to include("States: 3")
      expect(output).to include("Transitions: 2")
      expect(output).to include("Accept States: 1")
    end

    it "embeds Mermaid.js from CDN" do
      output = described_class.new(model).render
      expect(output).to include("https://cdn.jsdelivr.net/npm/mermaid/dist/mermaid.min.js")
    end

    it "includes Mermaid diagram" do
      output = described_class.new(model).render
      expect(output).to include('<pre class="mermaid">')
      expect(output).to include("stateDiagram-v2")
      expect(output).to include("State0: Start")
    end

    it "initializes Mermaid with proper configuration" do
      output = described_class.new(model).render
      expect(output).to include("mermaid.initialize")
      expect(output).to include("startOnLoad: true")
    end

    it "includes side panel for state details" do
      output = described_class.new(model).render
      expect(output).to include('<div class="side-panel"')
      expect(output).to include('id="panel"')
      expect(output).to include('id="panelTitle"')
      expect(output).to include('id="panelContent"')
    end

    it "includes search functionality" do
      output = described_class.new(model).render
      expect(output).to include('id="search"')
      expect(output).to include('placeholder="Search state..."')
    end

    it "includes show description checkbox" do
      output = described_class.new(model).render
      expect(output).to include('id="showDesc"')
      expect(output).to include("Show Descriptions")
    end

    it "checks description checkbox when option is true" do
      output = described_class.new(model, show_description: true).render
      expect(output).to include('id="showDesc" checked')
    end

    it "unchecks description checkbox when option is false" do
      output = described_class.new(model, show_description: false).render
      expect(output).to include('id="showDesc" >')
      expect(output).not_to include('id="showDesc" checked')
    end

    it "includes state data as JSON for JavaScript" do
      output = described_class.new(model).render
      expect(output).to include("const stateData =")
      expect(output).to include('"0"')
      expect(output).to include('"Start"')
      expect(output).to include('"Initial state"')
      expect(output).to include('"Accept"')
      expect(output).to include('"Final state"')
    end

    it "includes click event handler for states" do
      output = described_class.new(model).render
      expect(output).to include("addEventListener('click'")
      expect(output).to include("showState")
    end

    it "includes panel close functionality" do
      output = described_class.new(model).render
      expect(output).to include("function closePanel()")
      expect(output).to include("classList.remove('open')")
    end

    it "passes options to embedded Mermaid renderer" do
      output = described_class.new(model, direction: :TB).render
      expect(output).to include("direction TB")
    end

    context "with minimal model" do
      let(:minimal_model) do
        m = Automograph::Model.new(name: "Minimal")
        m.add_state(0, label: "Single")
        m
      end

      it "renders without errors" do
        output = described_class.new(minimal_model).render
        expect(output).to include("<!DOCTYPE html>")
        expect(output).to include("Minimal")
        expect(output).to include("States: 1")
        expect(output).to include("Transitions: 0")
        expect(output).to include("Accept States: 0")
      end
    end

    context "with states without descriptions" do
      let(:model_no_desc) do
        m = Automograph::Model.new(name: "No Desc")
        m.add_state(0, label: "S0")
        m.add_state(1, label: "S1")
        m.initial_state_id = 0
        m
      end

      it "includes states in JSON with null descriptions" do
        output = described_class.new(model_no_desc).render
        expect(output).to include("const stateData =")
        expect(output).to include('"S0"')
        expect(output).to include('"S1"')
      end
    end

    context "with custom title option" do
      it "uses custom title from options" do
        output = described_class.new(model, title: "Custom Title").render
        expect(output).to include("direction LR")
      end
    end
  end

  describe "private methods" do
    let(:formatter) { described_class.new(model) }

    describe "#mermaid_content" do
      it "delegates to Mermaid formatter" do
        content = formatter.send(:mermaid_content)
        expect(content).to include("stateDiagram-v2")
        expect(content).to include("State0: Start")
      end
    end

    describe "#state_data_json" do
      it "generates valid JSON with state data" do
        json_str = formatter.send(:state_data_json)
        data = JSON.parse(json_str)

        expect(data).to be_a(Hash)
        expect(data["0"]["label"]).to eq("Start")
        expect(data["0"]["description"]).to eq("Initial state")
        expect(data["1"]["label"]).to eq("Middle")
        expect(data["2"]["label"]).to eq("Accept")
        expect(data["2"]["description"]).to eq("Final state")
      end
    end
  end
end
