# frozen_string_literal: true

# Copyright (C) 2023 Red Hat, Inc.
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Tecla Key widget - individual keyboard key

module Tecla
  class Key < Gtk::Widget
    type_register

    signal_new('activated', GLib::Signal::RUN_LAST, nil, GLib::Type['void'])

    install_property(GLib::Param::String.new('name', 'name', 'Key name', nil,
                                             GLib::Param::READWRITE | GLib::Param::CONSTRUCT_ONLY))
    install_property(GLib::Param::String.new('label', 'label', 'Key label', nil, GLib::Param::READWRITE))

    def initialize(key_name = nil)
      super()
      @key_name = key_name
      @label = nil

      set_css_name('button')
      add_css_class('opaque')

      gesture = Gtk::GestureClick.new
      gesture.signal_connect('released') { signal_emit('activated') }
      add_controller(gesture)
    end

    def name
      @key_name
    end

    def label
      @label
    end

    def label=(value)
      return if @label == value

      @label = value
      queue_draw
      notify('label')
    end

    def set_label(value)
      self.label = value
    end

    def snapshot(snapshot_obj)
      return unless @label

      layout = create_pango_layout(@label)
      color = Gdk::RGBA.new(0, 0, 0, 1)

      begin
        style_context = style_context
        color = style_context.get_color if style_context
      rescue StandardError
        # Use default color if style context fails
      end

      width = self.width
      height = self.height

      ink_rect, logical_rect = layout.pixel_extents
      rect = logical_rect

      scale = [(height.to_f / rect.height * 0.75), 3.0].min
      scale = (scale * 4.0).round / 4.0

      x = (width / 2) - ((rect.width / 2) * scale)
      y = (height / 2) - ((rect.height / 2) * scale)

      snapshot_obj.translate(Graphene::Point.new(x, y))
      snapshot_obj.scale(scale, scale)
      snapshot_obj.append_layout(layout, color)
    end

    private

    def do_get_property(pspec)
      case pspec.name
      when 'name'
        @key_name
      when 'label'
        @label
      end
    end

    def do_set_property(pspec, value)
      case pspec.name
      when 'name'
        @key_name = value
      when 'label'
        self.label = value
      end
    end
  end

  Gtk::Widget.set_css_name(Key, 'button')
end
