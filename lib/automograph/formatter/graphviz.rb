# frozen_string_literal: true

module Automograph
  module Formatter
    # GraphViz DOT formatter
    class Graphviz < Base
      def render
        lines = []
        lines << "digraph #{sanitize_id(@model.name)} {"
        lines << "    rankdir=#{@options.direction};"
        lines << "    node [shape=box, style=rounded];"
        lines << ""

        # Initial state marker
        if @model.initial_state
          lines << '    __start__ [shape=point, width=0.2];'
          lines << "    __start__ -> State#{@model.initial_state_id};"
          lines << ""
        end

        # State definitions
        filtered_states.each do |state|
          attrs = state_attributes(state)
          lines << "    State#{state.id} [#{attrs}];"
        end
        lines << ""

        # Transitions
        filtered_transitions.each do |t|
          style = transition_style(t)
          lines << "    State#{t.from} -> State#{t.to} [label=\"#{escape_label(t.label)}\"#{style}];"
        end

        # Accept state markers
        @model.accept_states.each do |state|
          next unless filtered_states.include?(state)

          lines << ""
          lines << "    __accept_#{state.id}__ [shape=doublecircle, width=0.3, label=\"\"];"
          lines << "    State#{state.id} -> __accept_#{state.id}__;"
        end

        lines << "}"
        lines.join("\n")
      end

      private

      def sanitize_id(name)
        name.gsub(/[^a-zA-Z0-9_]/, '_')
      end

      def state_attributes(state)
        attrs = []
        label_parts = [state.label]
        if @options.show_description && state.description
          label_parts << "---"
          label_parts << state.description
        end
        attrs << "label=\"#{escape_label(label_parts.join("\\n"))}\""

        if state.accept? && @options.highlight_accept
          attrs << "shape=doublebox"
          attrs << "style=\"rounded,bold\""
        end

        if state.initial? && @options.highlight_initial
          attrs << "penwidth=2"
        end

        attrs.join(", ")
      end

      def transition_style(t)
        case t.type
        when :goto then ", style=dashed"
        when :reduce then ", style=dotted, color=gray"
        else ""
        end
      end
    end

    register :graphviz, Graphviz
    register :dot, Graphviz  # Alias
  end
end
