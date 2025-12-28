# Tecla

Tecla is a keyboard layout viewer.

Tecla uses GTK4/Libadwaita for UI, and libxkbcommon to deal with keyboard maps.

## Ruby GTK4 Version

This is the Ruby GTK4 port of Tecla. It provides the same functionality as the
original C version but is written in Ruby using the gtk4 and libadwaita gems.

### Requirements

- Ruby 3.0+
- GTK4
- Libadwaita
- libxkbcommon

### Installation

```bash
bundle install
```

### Running

```bash
# Run directly
./bin/tecla

# Or with bundle
bundle exec bin/tecla

# To view a specific layout
./bin/tecla us
./bin/tecla de
./bin/tecla fr+azerty
```

## How to report bugs

If you found a problem or have a feature suggestion, please report the
issue to the GNOME [bug tracking system](https://gitlab.gnome.org/GNOME/tecla/issues).
