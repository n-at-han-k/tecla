# frozen_string_literal: true

# Copyright (C) 2023 Red Hat, Inc.
# SPDX-License-Identifier: GPL-2.0-or-later
#
# FFI bindings for libxkbcommon

require 'ffi'

module Tecla
  module Xkb
    extend FFI::Library
    ffi_lib 'xkbcommon'

    XKB_CONTEXT_NO_DEFAULT_INCLUDES = 1 << 0
    XKB_KEYMAP_COMPILE_NO_FLAGS = 0
    XKB_KEYMAP_FORMAT_TEXT_V1 = 1

    typedef :pointer, :xkb_context
    typedef :pointer, :xkb_keymap
    typedef :uint32, :xkb_keycode_t
    typedef :uint32, :xkb_keysym_t
    typedef :uint32, :xkb_layout_index_t
    typedef :uint32, :xkb_level_index_t

    attach_function :xkb_context_new, [:int], :xkb_context
    attach_function :xkb_context_ref, [:xkb_context], :xkb_context
    attach_function :xkb_context_unref, [:xkb_context], :void
    attach_function :xkb_context_include_path_append, [:xkb_context, :string], :int
    attach_function :xkb_context_include_path_append_default, [:xkb_context], :int

    attach_function :xkb_keymap_new_from_names, [:xkb_context, :pointer, :int], :xkb_keymap
    attach_function :xkb_keymap_new_from_string, [:xkb_context, :string, :int, :int], :xkb_keymap
    attach_function :xkb_keymap_ref, [:xkb_keymap], :xkb_keymap
    attach_function :xkb_keymap_unref, [:xkb_keymap], :void

    attach_function :xkb_keymap_key_get_name, [:xkb_keymap, :xkb_keycode_t], :string
    attach_function :xkb_keymap_key_by_name, [:xkb_keymap, :string], :xkb_keycode_t
    attach_function :xkb_keymap_key_get_syms_by_level, [
      :xkb_keymap,
      :xkb_keycode_t,
      :xkb_layout_index_t,
      :xkb_level_index_t,
      :pointer
    ], :int
    attach_function :xkb_keymap_layout_get_name, [:xkb_keymap, :xkb_layout_index_t], :string

    class RuleNames < FFI::Struct
      layout :rules, :pointer,
             :model, :pointer,
             :layout, :pointer,
             :variant, :pointer,
             :options, :pointer
    end

    class << self
      def create_xkb_context
        ctx = xkb_context_new(XKB_CONTEXT_NO_DEFAULT_INCLUDES)

        xdg_config = ENV['XDG_CONFIG_HOME']
        home = ENV['HOME']

        if xdg_config
          xkb_path = File.join(xdg_config, 'xkb')
          xkb_context_include_path_append(ctx, xkb_path)
        elsif home
          xkb_path = File.join(home, '.config', 'xkb')
          xkb_context_include_path_append(ctx, xkb_path)
        end

        xkb_context_include_path_append_default(ctx)
        ctx
      end

      def create_keymap_from_names(layout_name)
        ctx = create_xkb_context

        layout, variant = parse_layout_name(layout_name)

        rules_ptr = FFI::MemoryPointer.from_string('evdev')
        model_ptr = FFI::MemoryPointer.from_string('pc105')
        layout_ptr = FFI::MemoryPointer.from_string(layout)
        variant_ptr = variant ? FFI::MemoryPointer.from_string(variant) : nil

        rule_names = RuleNames.new
        rule_names[:rules] = rules_ptr
        rule_names[:model] = model_ptr
        rule_names[:layout] = layout_ptr
        rule_names[:variant] = variant_ptr
        rule_names[:options] = nil

        keymap = xkb_keymap_new_from_names(ctx, rule_names.to_ptr, 0)
        xkb_context_unref(ctx)

        keymap
      end

      def parse_layout_name(name)
        sep_index = name.index('+') || name.index(' ') || name.index("\t")
        if sep_index
          layout = name[0...sep_index]
          variant = name[(sep_index + 1)..]
          [layout, variant]
        else
          [name, nil]
        end
      end

      def get_key_syms(keymap, keycode, group, level)
        syms_ptr = FFI::MemoryPointer.new(:pointer)
        n_syms = xkb_keymap_key_get_syms_by_level(keymap, keycode, group, level, syms_ptr)

        return [] if n_syms == 0

        syms_array = syms_ptr.read_pointer
        return [] if syms_array.null?

        n_syms.times.map { |i| syms_array.get_uint32(i * 4) }
      end
    end
  end
end
