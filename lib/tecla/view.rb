# frozen_string_literal: true

# Copyright (C) 2023 Red Hat, Inc.
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Tecla View widget - keyboard layout display

module Tecla
  class View < Gtk::Widget
    type_register

    LEVEL2_PRESSED = 1 << 0
    LEVEL3_PRESSED = 1 << 1
    LEVEL5_PRESSED = 1 << 2

    signal_new('key-activated', GLib::Signal::RUN_LAST, nil, GLib::Type['void'],
               GLib::Type['gchararray'], Gtk::Widget.gtype)

    install_property(GLib::Param::Object.new('model', 'Model', 'Keyboard model',
                                             GLib::Object.gtype, GLib::Param::READWRITE))
    install_property(GLib::Param::Int.new('level', 'Level', 'Current level',
                                          0, 2**31 - 1, 0, GLib::Param::READABLE))
    install_property(GLib::Param::Int.new('num-levels', 'Number of levels', 'Number of levels',
                                          0, 2**31 - 1, 0, GLib::Param::READABLE))

    def initialize
      super()
      @keys_by_name = {}
      @model = nil
      @model_changed_handler = nil
      @level2_keys = []
      @level3_keys = []
      @level5_keys = []
      @toggled_levels = 0
      @level = 0

      set_focusable(true)
      setup_layout
      construct_grid

      controller = Gtk::EventControllerKey.new
      controller.signal_connect('key-pressed') { |_ctrl, keyval, keycode, mods| on_key_pressed(keyval, keycode, mods) }
      controller.signal_connect('key-released') { |_ctrl, keyval, keycode, mods| on_key_released(keyval, keycode, mods) }
      add_controller(controller)
    end

    def model
      @model
    end

    def model=(value)
      return if @model == value

      if @model && @model_changed_handler
        @model.signal_handler_disconnect(@model_changed_handler)
        @model_changed_handler = nil
      end

      @model = value

      if @model
        @model_changed_handler = @model.signal_connect('changed') { on_model_changed }
      end

      on_model_changed
    end

    def set_model(model)
      self.model = model
    end

    def current_level
      @level
    end

    def current_level=(level)
      @toggled_levels = level & (LEVEL5_PRESSED | LEVEL3_PRESSED | LEVEL2_PRESSED)
      update_toggled_key_list(@level2_keys, LEVEL2_PRESSED)
      update_toggled_key_list(@level3_keys, LEVEL3_PRESSED)
      update_toggled_key_list(@level5_keys, LEVEL5_PRESSED)
      update_level
    end

    def set_current_level(level)
      self.current_level = level
    end

    def num_levels
      if !@level2_keys.empty? && !@level3_keys.empty? && !@level5_keys.empty?
        8
      elsif !@level2_keys.empty? && !@level3_keys.empty?
        4
      elsif !@level3_keys.empty? || !@level2_keys.empty?
        2
      else
        1
      end
    end

    private

    def setup_layout
      @aspect_frame = Gtk::AspectFrame.new
      @grid = Gtk::Grid.new
      @grid.set_column_homogeneous(true)
      @grid.set_column_spacing(6)
      @grid.set_row_homogeneous(true)
      @grid.set_row_spacing(6)
      @grid.set_direction(:ltr)

      @aspect_frame.set_child(@grid)
      @aspect_frame.set_parent(self)

      set_layout_manager(Gtk::BinLayout.new)
    end

    def construct_grid
      PC105_LAYOUT.each_with_index do |row, row_idx|
        anchor = 0
        row.each do |key_def|
          next unless key_def.name

          left = anchor
          top = key_def.height >= 0 ? row_idx : row_idx + key_def.height.to_i + 1
          width = ([key_def.width, 1].max * 4).to_i
          height = [key_def.height.abs, 1].max.to_i

          button = Key.new(key_def.name)
          button.signal_connect('activated') { on_key_activated(button) }
          button.add_css_class('tecla-key')

          @grid.attach(button, left, top, width, height)
          anchor += width

          existing = @keys_by_name[key_def.name]
          if existing
            pair_state(existing, button)
          else
            @keys_by_name[key_def.name] = button
          end
        end
      end
    end

    def pair_state(widget1, widget2)
      widget1.signal_connect('state-flags-changed') do |w, _old_flags|
        flags = w.state_flags
        widget2.set_state_flags(flags, true) if flags != widget2.state_flags
      end
      widget2.signal_connect('state-flags-changed') do |w, _old_flags|
        flags = w.state_flags
        widget1.set_state_flags(flags, true) if flags != widget1.state_flags
      end

      widget1.bind_property('label', widget2, 'label', GLib::BindingFlags::BIDIRECTIONAL | GLib::BindingFlags::SYNC_CREATE)
    end

    def on_key_activated(key)
      name = key.name
      signal_emit('key-activated', name, key)
      update_toggled_keys(name)
      update_level
    end

    def on_key_pressed(keyval, keycode, _modifiers)
      return false unless @model

      name = @model.keycode_key(keycode)
      key = @keys_by_name[name]

      key&.set_state_flags(Gtk::StateFlags::ACTIVE, false)

      update_toggled_keys(name)
      update_level
      false
    end

    def on_key_released(keyval, keycode, _modifiers)
      return false unless @model

      name = @model.keycode_key(keycode)
      key = @keys_by_name[name]

      key&.unset_state_flags(Gtk::StateFlags::ACTIVE)

      signal_emit('key-activated', name, key) if key
      false
    end

    def update_toggled_keys(pressed_key_name)
      name = pressed_key_name

      if @level2_keys.include?(name)
        @toggled_levels ^= LEVEL2_PRESSED
      elsif @level3_keys.include?(name)
        @toggled_levels ^= LEVEL3_PRESSED
      elsif @level5_keys.include?(name)
        @toggled_levels ^= LEVEL5_PRESSED
      end

      update_toggled_key_list(@level2_keys, LEVEL2_PRESSED)
      update_toggled_key_list(@level3_keys, LEVEL3_PRESSED)
      update_toggled_key_list(@level5_keys, LEVEL5_PRESSED)
    end

    def update_toggled_key_list(keys, flag)
      keys.each do |name|
        key = @keys_by_name[name]
        next unless key

        if (@toggled_levels & flag) != 0
          key.set_state_flags(Gtk::StateFlags::SELECTED, false)
        else
          key.unset_state_flags(Gtk::StateFlags::SELECTED)
        end
      end
    end

    def update_level
      level = @toggled_levels & (LEVEL5_PRESSED | LEVEL3_PRESSED | LEVEL2_PRESSED)
      return if @level == level

      @level = level
      notify('level')
      update_view
    end

    def on_model_changed
      @toggled_levels = 0
      @level = 0

      update_toggled_key_list(@level2_keys, LEVEL2_PRESSED)
      update_toggled_key_list(@level3_keys, LEVEL3_PRESSED)
      update_toggled_key_list(@level5_keys, LEVEL5_PRESSED)
      update_level

      @level2_keys.clear
      @level3_keys.clear
      @level5_keys.clear

      update_view

      notify('num-levels')
      notify('level')
    end

    def update_view
      @keys_by_name.each do |name, key|
        update_key_from_model(name, key)
      end
    end

    def update_key_from_model(name, key)
      return unless @model

      keycode = @model.key_keycode(name)
      keyval = @model.keyval(0, keycode)
      return if keyval.zero?

      action = nil

      case keyval
      when Gdk::KEY_Shift_L, Gdk::KEY_Shift_R
        @level2_keys << name unless @level2_keys.include?(name)
        action = '⬆'
      when Gdk::KEY_ISO_Level3_Shift
        @level3_keys << name unless @level3_keys.include?(name)
        action = '⎇'
      when Gdk::KEY_ISO_Level5_Shift, Gdk::KEY_ISO_Level5_Latch
        @level5_keys << name unless @level5_keys.include?(name)
        action = '⎇5'
      end

      action ||= @model.key_label(@level, name)
      key.set_label(action)
    end

    def do_get_property(pspec)
      case pspec.name
      when 'model'
        @model
      when 'level'
        @level
      when 'num-levels'
        num_levels
      end
    end

    def do_set_property(pspec, value)
      case pspec.name
      when 'model'
        self.model = value
      end
    end

    def finalize
      @aspect_frame&.unparent
      super
    end
  end
end
