# frozen_string_literal: true

module Automograph
  module Formatter
    # Mermaid state diagram formatter
    class Mermaid < Base
      def render
        lines = []
        lines << "stateDiagram-v2"
        lines << "    direction #{@options.direction}"
        lines << ""

        # Initial state transition
        if @model.initial_state
          lines << "    [*] --> State#{@model.initial_state_id}"
          lines << ""
        end

        # State definitions
        filtered_states.each do |state|
          lines << state_definition(state)
          lines << note_definition(state) if @options.show_description && state.description
          lines << ""
        end

        # Transitions
        filtered_transitions.each do |t|
          lines << "    State#{t.from} --> State#{t.to} : #{escape_label(t.label)}"
        end

        # Accept states to final
        @model.accept_states.each do |state|
          lines << "    State#{state.id} --> [*]" if filtered_states.include?(state)
        end

        lines.join("\n")
      end

      private

      def state_definition(state)
        suffix = state.accept? ? " ✓" : ""
        "    State#{state.id}: #{state.label}#{suffix}"
      end

      def note_definition(state)
        desc = state.description.gsub("\n", "\\n")
        <<~NOTE.chomp
              note right of State#{state.id}
                  #{desc}
              end note
        NOTE
      end
    end

    register :mermaid, Mermaid
  end
end
