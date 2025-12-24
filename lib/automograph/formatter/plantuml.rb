# frozen_string_literal: true

module Automograph
  module Formatter
    # PlantUML state diagram formatter
    class Plantuml < Base
      def render
        lines = []
        lines << "@startuml"
        lines << "title #{@model.name}"
        lines << "left to right direction" if @options.direction == :LR
        lines << ""

        # State definitions
        filtered_states.each do |state|
          lines << state_definition(state)
        end
        lines << ""

        # Initial state
        if @model.initial_state
          lines << "[*] --> State#{@model.initial_state_id}"
        end

        # Transitions
        filtered_transitions.each do |t|
          arrow = transition_arrow(t)
          lines << "State#{t.from} #{arrow} State#{t.to} : #{escape_label(t.label)}"
        end

        # Accept states
        @model.accept_states.each do |state|
          lines << "State#{state.id} --> [*]" if filtered_states.include?(state)
        end

        lines << ""
        lines << "@enduml"
        lines.join("\n")
      end

      private

      def state_definition(state)
        lines = []
        lines << "state \"#{state.label}\" as State#{state.id}"

        if @options.show_description && state.description
          state.description.each_line do |line|
            lines << "State#{state.id} : #{line.strip}"
          end
        end

        lines.join("\n")
      end

      def transition_arrow(t)
        case t.type
        when :goto then "-->"
        when :reduce then "-[dotted]->"
        else "-->"
        end
      end
    end

    register :plantuml, Plantuml
    register :puml, Plantuml  # Alias
  end
end
