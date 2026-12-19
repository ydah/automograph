<div align="center">

# Automograph

<p align="center">
  <a href="https://rubygems.org/gems/automograph"><img src="https://img.shields.io/gem/v/automograph?style=flat-square&amp;label=gem&amp;color=319e8c&amp;logo=rubygems&amp;logoColor=white" alt="RubyGems version"></a>
  <a href="https://rubygems.org/gems/automograph"><img src="https://img.shields.io/gem/dt/automograph?style=flat-square&amp;label=downloads&amp;color=4d69af" alt="Total RubyGems downloads"></a>
  <a href="automograph.gemspec"><img src="https://img.shields.io/badge/Ruby-2.5%2B-cc342d?style=flat-square&amp;logo=ruby&amp;logoColor=white" alt="Ruby &gt;= 2.5.0"></a>
  <a href="https://rubygems.org/gems/automograph"><img src="https://img.shields.io/badge/license-MIT-356aa0?style=flat-square" alt="MIT license"></a>
</p>

<p align="center">
  <a href="https://github.com/ydah/automograph/issues"><img src="https://img.shields.io/github/issues/ydah/automograph?style=flat-square&amp;label=issues" alt="Open issues"></a>
  <a href="https://github.com/ydah/automograph/commits/main"><img src="https://img.shields.io/github/last-commit/ydah/automograph/main?style=flat-square&amp;label=last+commit" alt="Last commit"></a>
</p>

<p align="center">
  <a href="#features">Features</a> · <a href="#installation">Installation</a> · <a href="#usage">Usage</a> · <a href="#license">License</a> · <a href="#contributing">Contributing</a>
</p>

</div>

A pure Ruby library for visualizing automata and state machines. Supports multiple output formats including Mermaid, GraphViz DOT, PlantUML, and interactive HTML.

## Features

- Runs as Pure Ruby code with no external dependencies.
- Exports to multiple formats such as HTML, Mermaid, GraphViz DOT, and PlantUML.
- Adopts a generic model to work with any automaton or state machine, not just Lrama.
- Produces interactive HTML for browsing states with click-to-view details.
- Remains customizable to let you control layout, styling, and filtering.

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'automograph'
```

Or install it yourself as:

```bash
gem install automograph
```

## Usage

### Basic Example

```ruby
require 'automograph'

# Create a model
model = Automograph::Model.new(name: "Simple DFA")
model.add_state(0, label: "Start", initial: true)
model.add_state(1, label: "Middle")
model.add_state(2, label: "Accept", accept: true)
model.add_transition(from: 0, to: 1, label: "a")
model.add_transition(from: 1, to: 2, label: "b")
model.initial_state_id = 0

# Render to HTML
html = Automograph.render(model, format: :html)
File.write("diagram.html", html)

# Or use render_to_file
Automograph.render_to_file(model, "diagram.html")  # Auto-detects format from extension
Automograph.render_to_file(model, "diagram.mmd")   # Mermaid
Automograph.render_to_file(model, "diagram.dot")   # GraphViz
Automograph.render_to_file(model, "diagram.puml")  # PlantUML
```

### From JSON

```ruby
json = {
  name: "LALR(1) Automaton",
  states: [
    { id: 0, label: "State 0", initial: true, description: "$accept → • S $end" },
    { id: 1, label: "State 1", description: "S → A • B" },
    { id: 2, label: "State 2", accept: true, description: "S → A B •" }
  ],
  transitions: [
    { from: 0, to: 1, label: "A", type: "shift" },
    { from: 1, to: 2, label: "B", type: "shift" }
  ]
}

model = Automograph::Model.from_hash(json)
Automograph.render_to_file(model, "output.html")
```

### With Options

```ruby
Automograph.render(model,
  format: :html,
  direction: :TB,              # Top to Bottom (default: :LR)
  show_description: true,      # Show state descriptions (default: true)
  highlight_accept: true,      # Highlight accept states (default: true)
  highlight_initial: true,     # Highlight initial state (default: true)
  max_states: 50,              # Limit number of states displayed
  title: "My Automaton"        # Custom title
)
```

## Output Formats

- HTML (Mermaid Embedded)
- Mermaid
- GraphViz DOT
- PlantUML

## License

MIT License

## Contributing

Bug reports and pull requests are welcome on GitHub.
