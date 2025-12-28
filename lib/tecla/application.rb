# frozen_string_literal: true

# Copyright (C) 2023 Red Hat, Inc.
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Tecla Application - main application class

module Tecla
  class Application < Adw::Application
    Instance = Struct.new(:window, :view, :model, keyword_init: true)

    def initialize
      super(application_id: APP_ID, flags: Gio::ApplicationFlags::HANDLES_COMMAND_LINE)

      @observer = nil
      @main_instance = nil
      @instances = []
      @layout = nil
      @parent_handle = nil
      @current_popover = nil

      setup_options
      setup_signals
    end

    def run(argv = ARGV)
      super(argv)
    end

    private

    def setup_options
      add_main_option('parent-handle', 0, GLib::OptionFlags::NONE,
                      GLib::OptionArg::STRING, 'Attach to a parent window', 'Window handle')
      add_main_option('version', 0, GLib::OptionFlags::NONE,
                      GLib::OptionArg::NONE, 'Display version number', nil)
    end

    def setup_signals
      signal_connect('command-line') do |_app, command_line|
        handle_command_line(command_line)
      end

      signal_connect('activate') do
        on_activate
      end

      signal_connect('handle-local-options') do |_app, options|
        handle_local_options(options)
      end
    end

    def handle_command_line(command_line)
      argv = command_line.arguments
      options = command_line.options_dict

      if argv.length > 1
        @layout = argv[1]
        @parent_handle = nil
        @parent_handle = options.lookup_value('parent-handle')&.string if options.contains('parent-handle')
      end

      activate
      0
    end

    def handle_local_options(options)
      if options.contains('version')
        puts "#{APP_ID} #{VERSION}"
        return 0
      end

      -1
    end

    def on_activate
      layout = @layout
      @layout = nil
      parent_handle = @parent_handle
      @parent_handle = nil

      if layout.nil?
        activate_main_window
      else
        activate_layout_window(layout, parent_handle)
      end
    end

    def activate_main_window
      if @main_instance.nil?
        @main_instance = Instance.new
        @main_instance.window, @main_instance.view = create_window
      end

      if @observer.nil?
        @observer = KeymapObserver.new
        @observer.signal_connect('notify::keymap') { on_observer_keymap_changed }
        @observer.signal_connect('notify::group') { on_observer_group_changed }
      end

      @main_instance.window.present
    end

    def activate_layout_window(layout, _parent_handle)
      instance = Instance.new
      instance.window, instance.view = create_window

      instance.model = Model.from_layout_name(layout)

      if instance.model
        connect_model(instance.window, instance.view, instance.model)
        update_title(instance.window, instance.model)
      end

      instance.window.signal_connect('close-request') do
        @instances.delete(instance)
        false
      end

      @instances << instance
      instance.window.present
    end

    def create_window
      window = Adw::Window.new
      window.set_default_size(800, 400)
      window.set_modal(true)

      shortcut_controller = Gtk::ShortcutController.new
      shortcut_controller.set_scope(Gtk::ShortcutScope::MANAGED)

      escape_shortcut = Gtk::Shortcut.new(
        Gtk::ShortcutTrigger.parse_string('Escape'),
        Gtk::NamedAction.new('window.close')
      )
      shortcut_controller.add_shortcut(escape_shortcut)

      ctrl_q_shortcut = Gtk::Shortcut.new(
        Gtk::ShortcutTrigger.parse_string('<ctrl>Q'),
        Gtk::NamedAction.new('window.close')
      )
      shortcut_controller.add_shortcut(ctrl_q_shortcut)

      window.add_controller(shortcut_controller)

      toolbar_view = Adw::ToolbarView.new
      header_bar = Adw::HeaderBar.new
      toolbar_view.add_top_bar(header_bar)

      aspect_frame = Gtk::AspectFrame.new
      aspect_frame.set_margin_start(18)
      aspect_frame.set_margin_end(18)
      aspect_frame.set_margin_top(6)
      aspect_frame.set_margin_bottom(18)

      main_box = Gtk::Box.new(:vertical, 18)
      main_box.set_vexpand(true)

      view = View.new
      view.set_vexpand(true)
      main_box.append(view)

      levels_box = Gtk::Box.new(:horizontal, 6)
      levels_box.set_halign(:center)

      view.signal_connect('notify::num-levels') do
        update_levels_box(view, levels_box)
      end

      main_box.append(levels_box)
      aspect_frame.set_child(main_box)
      toolbar_view.set_content(aspect_frame)
      window.set_content(toolbar_view)

      add_window(window)
      load_css

      [window, view]
    end

    def load_css
      css_provider = Gtk::CssProvider.new
      css_content = <<~CSS
        button.tecla-key {
            font-family: Noto Sans, Cantarell;
            font-weight: 400;
        }

        button.tecla-key:selected {
            background-color: @accent_bg_color;
            color: @accent_fg_color;
        }
      CSS
      css_provider.load_from_data(css_content)

      Gtk::StyleContext.add_provider_for_display(
        Gdk::Display.default,
        css_provider,
        Gtk::STYLE_PROVIDER_PRIORITY_APPLICATION
      )
    end

    def update_levels_box(view, levels_box)
      child = levels_box.first_child
      while child
        next_child = child.next_sibling
        levels_box.remove(child)
        child = next_child
      end

      num_levels = view.num_levels

      num_levels.times do |i|
        button = Gtk::Button.new(label: (i + 1).to_s)
        button.add_css_class('toggle')
        button.add_css_class('pill')
        button.set_focusable(false)
        levels_box.append(button)

        button.signal_connect('clicked') do
          view.set_current_level(i)
        end

        view.signal_connect('notify::level') do
          level = view.current_level
          if level == i
            button.set_state_flags(Gtk::StateFlags::CHECKED, false)
          else
            button.unset_state_flags(Gtk::StateFlags::CHECKED)
          end
        end
      end
    end

    def update_title(window, model)
      title = "Keyboard Layout - #{model.name}"
      window.set_title(title)
    end

    def connect_model(window, view, model)
      view.set_model(model)

      model.signal_connect('notify::name') do
        update_title(window, model)
      end

      view.signal_connect('key-activated') do |_view, name, widget|
        on_key_activated(view, model, name, widget)
      end
    end

    def on_observer_keymap_changed
      return unless @main_instance

      xkb_keymap = @observer.xkb_keymap
      return if xkb_keymap.nil? || xkb_keymap.null?

      model = Model.from_xkb_keymap(xkb_keymap)
      connect_model(@main_instance.window, @main_instance.view, model)
      update_title(@main_instance.window, model)
      @main_instance.model = model
    end

    def on_observer_group_changed
      return unless @main_instance&.model

      group = @observer.group
      @main_instance.model.group = group
    end

    def on_key_activated(view, model, name, widget)
      if @current_popover
        current_parent = @current_popover.parent
        if current_parent == widget
          @current_popover.popdown
          return
        end
        @current_popover.popdown
      end

      return unless widget

      popover = create_popover(view, model, name)
      return unless popover

      widget.set_state_flags(Gtk::StateFlags::ACTIVE, false)
      popover.set_parent(widget)
      popover.popup
      @current_popover = popover
    end

    def create_popover(view, model, name)
      keycode = model.key_keycode(name)
      num_levels = view.num_levels

      key_info = []
      num_levels.times do |level|
        keyval = model.keyval(level, keycode)
        next if keyval.zero?

        key_info << { level: level, keyval: keyval }
      end

      return nil if key_info.length < 2

      box = Gtk::Box.new(:vertical, 6)
      box.set_margin_start(12)
      box.set_margin_end(12)
      box.set_margin_top(12)
      box.set_margin_bottom(12)

      key_info.each do |info|
        hbox = Gtk::Box.new(:horizontal, 6)

        level_label = Gtk::Label.new((info[:level] + 1).to_s)
        level_label.add_css_class('heading')
        hbox.append(level_label)

        label_text = model.key_label(info[:level], name)
        etching = Key.new(nil)
        etching.set_label(label_text)
        etching.add_css_class('tecla-key')
        etching.set_sensitive(false)
        hbox.append(etching)

        desc = Gtk::Label.new(Gdk.keyval_name(info[:keyval]))
        hbox.append(desc)

        box.append(hbox)
      end

      popover = Gtk::Popover.new
      popover.set_child(box)
      popover.set_autohide(false)
      popover.set_position(:top)

      popover.signal_connect_after('closed') do
        parent = popover.parent
        parent&.unset_state_flags(Gtk::StateFlags::ACTIVE)
        @current_popover = nil if @current_popover == popover

        GLib::Idle.add do
          popover.unparent
          false
        end
      end

      popover
    end
  end
end
