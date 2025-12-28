# frozen_string_literal: true

# Copyright (C) 2023 Red Hat, Inc.
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Tecla Keymap Observer - monitors keyboard layout changes

module Tecla
  class KeymapObserver < GLib::Object
    type_register

    install_property(GLib::Param::Pointer.new('keymap', 'Keymap', 'XKB Keymap', GLib::Param::READABLE))
    install_property(GLib::Param::Int.new('group', 'Group', 'Keyboard group',
                                          0, 2**31 - 1, 0, GLib::Param::READABLE))

    attr_reader :xkb_keymap, :group

    def initialize
      super()
      @xkb_keymap = nil
      @group = 0

      setup_keymap_monitoring
    end

    private

    def setup_keymap_monitoring
      display = Gdk::Display.default
      return unless display

      seat = display.default_seat
      return unless seat

      keyboard = seat.keyboard
      return unless keyboard

      load_default_keymap

      keyboard.signal_connect('keys-changed') do
        load_default_keymap
      end
    end

    def load_default_keymap
      ctx = Xkb.create_xkb_context

      rule_names = Xkb::RuleNames.new
      rules_ptr = FFI::MemoryPointer.from_string('evdev')
      model_ptr = FFI::MemoryPointer.from_string('pc105')
      rule_names[:rules] = rules_ptr
      rule_names[:model] = model_ptr
      rule_names[:layout] = nil
      rule_names[:variant] = nil
      rule_names[:options] = nil

      @xkb_keymap = Xkb.xkb_keymap_new_from_names(ctx, rule_names.to_ptr, 0)
      Xkb.xkb_context_unref(ctx)

      notify('keymap') unless @xkb_keymap.nil? || @xkb_keymap.null?
    end

    def do_get_property(pspec)
      case pspec.name
      when 'keymap'
        @xkb_keymap
      when 'group'
        @group
      end
    end
  end
end
