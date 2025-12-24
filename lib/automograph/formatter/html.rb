# frozen_string_literal: true

require "erb"

module Automograph
  module Formatter
    # HTML formatter with embedded Mermaid diagram
    class Html < Base
      TEMPLATE = <<~'HTML'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= @model.name %></title>
    <script src="https://cdn.jsdelivr.net/npm/mermaid/dist/mermaid.min.js"></script>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; background: #f5f5f5; }
        .header { background: #2d3748; color: white; padding: 1rem 2rem; }
        .header h1 { font-size: 1.25rem; font-weight: 500; }
        .stats { font-size: 0.875rem; opacity: 0.8; margin-top: 0.5rem; }
        .controls { background: white; padding: 0.75rem 2rem; border-bottom: 1px solid #e2e8f0; }
        .controls label { margin-right: 1rem; font-size: 0.875rem; }
        .diagram-container { padding: 2rem; overflow: auto; height: calc(100vh - 120px); }
        .mermaid { background: white; padding: 2rem; border-radius: 8px; box-shadow: 0 1px 3px rgba(0,0,0,0.1); }
        .side-panel {
            position: fixed;
            right: -400px;
            top: 0;
            width: 400px;
            height: 100vh;
            background: white;
            box-shadow: -2px 0 10px rgba(0,0,0,0.1);
            transition: right 0.3s;
            z-index: 100;
        }
        .side-panel.open { right: 0; }
        .panel-header {
            padding: 1rem;
            background: #2d3748;
            color: white;
            display: flex;
            justify-content: space-between;
        }
        .panel-content {
            padding: 1rem;
            overflow-y: auto;
            max-height: calc(100vh - 60px);
        }
        .panel-content pre {
            background: #f7fafc;
            padding: 1rem;
            border-radius: 4px;
            font-size: 0.875rem;
            white-space: pre-wrap;
        }
        .close-btn {
            background: none;
            border: none;
            color: white;
            font-size: 1.5rem;
            cursor: pointer;
        }
    </style>
</head>
<body>
    <div class="header">
        <h1><%= @model.name %></h1>
        <div class="stats">
            States: <%= @model.states.size %> |
            Transitions: <%= @model.transitions.size %> |
            Accept States: <%= @model.accept_states.size %>
        </div>
    </div>
    <div class="controls">
        <label>
            <input type="checkbox" id="showDesc" <%= @options.show_description ? 'checked' : '' %>>
            Show Descriptions
        </label>
        <input type="text" placeholder="Search state..." id="search" style="padding: 0.25rem 0.5rem;">
    </div>
    <div class="diagram-container">
        <pre class="mermaid">
<%= mermaid_content %>
        </pre>
    </div>
    <div class="side-panel" id="panel">
        <div class="panel-header">
            <span id="panelTitle">State Details</span>
            <button class="close-btn" onclick="closePanel()">&times;</button>
        </div>
        <div class="panel-content">
            <pre id="panelContent"></pre>
        </div>
    </div>
    <script>
        mermaid.initialize({ startOnLoad: true, theme: 'neutral', securityLevel: 'loose' });
        const stateData = <%= state_data_json %>;
        document.querySelector('.mermaid').addEventListener('click', e => {
            const node = e.target.closest('.node');
            if (node) {
                const id = node.id.replace('state-', '').replace('State', '');
                showState(id);
            }
        });
        function showState(id) {
            const state = stateData[id];
            if (!state) return;
            document.getElementById('panelTitle').textContent = state.label;
            document.getElementById('panelContent').textContent = state.description || 'No description';
            document.getElementById('panel').classList.add('open');
        }
        function closePanel() {
            document.getElementById('panel').classList.remove('open');
        }
        document.getElementById('search').addEventListener('input', e => {
            const q = e.target.value.toLowerCase();
            document.querySelectorAll('.node').forEach(n => {
                n.style.opacity = n.textContent.toLowerCase().includes(q) ? '1' : '0.3';
            });
        });
    </script>
</body>
</html>
      HTML

      def render
        ERB.new(TEMPLATE, trim_mode: '-').result(binding)
      end

      private

      def mermaid_content
        Mermaid.new(@model, **@options.to_h).render
      end

      def state_data_json
        data = {}
        @model.states.each do |id, state|
          data[id] = { label: state.label, description: state.description }
        end
        JSON.generate(data)
      end
    end

    register :html, Html
  end
end
