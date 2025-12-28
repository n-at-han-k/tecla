# frozen_string_literal: true

# Copyright (C) 2023 Red Hat, Inc.
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Tecla keyboard model - wraps XKB keymap

module Tecla
  class Model < GLib::Object
    type_register

    NOTABLE_CHARS = {
      0x00a0 => '⍽',     # NO-BREAK SPACE
      0x00ad => 'SHY',   # SOFT HYPHEN
      0x034f => 'CGJ',   # COMBINING GRAPHEME JOINER
      0x061c => 'ALM',   # ARABIC LETTER MARK
      0x200b => 'ZWS',   # ZERO WIDTH SPACE
      0x200c => 'ZWNJ',  # ZERO WIDTH NON-JOINER
      0x200d => 'ZWJ',   # ZERO WIDTH JOINER
      0x200e => 'LRM',   # LEFT-TO-RIGHT MARK
      0x200f => 'RLM',   # RIGHT-TO-LEFT MARK
      0x2028 => 'LS',    # LINE SEPARATOR
      0x2029 => 'PS',    # PARAGRAPH SEPARATOR
      0x202a => 'LRE',   # LEFT-TO-RIGHT EMBEDDING
      0x202b => 'RLE',   # RIGHT-TO-LEFT EMBEDDING
      0x202c => 'PDF',   # POP DIRECTIONAL FORMATTING
      0x202d => 'LRO',   # LEFT-TO-RIGHT OVERRIDE
      0x202e => 'RLO',   # RIGHT-TO-LEFT OVERRIDE
      0x202f => '⍽',     # NARROW NO-BREAK SPACE
      0x2060 => 'WJ',    # WORD JOINER
      0x2061 => 'FA',    # FUNCTION APPLICATION
      0x2062 => 'IT',    # INVISIBLE TIMES
      0x2063 => 'IS',    # INVISIBLE SEPARATOR
      0x2066 => 'LRI',   # LEFT-TO-RIGHT ISOLATE
      0x2067 => 'RLI',   # RIGHT-TO-LEFT ISOLATE
      0x2068 => 'FSI',   # FIRST STRONG ISOLATE
      0x2069 => 'PDI',   # POP DIRECTIONAL ISOLATE
      0xfeff => 'ZWNBS'  # ZERO WIDTH NO-BREAK SPACE
    }.freeze

    KEY_LABELS = {
      Gdk::KEY_Mode_switch => '',
      Gdk::KEY_ISO_Level3_Shift => '⎇',
      Gdk::KEY_ISO_Level5_Shift => '⎇5',
      Gdk::KEY_ISO_Level5_Latch => '⎇5',
      Gdk::KEY_ISO_Level5_Lock => '⎇5',
      Gdk::KEY_Delete => '⌦',
      Gdk::KEY_BackSpace => '⌫',
      Gdk::KEY_space => '',
      Gdk::KEY_dead_grave => '◌̀',
      Gdk::KEY_dead_abovecomma => '̓◌̓',
      Gdk::KEY_dead_abovereversedcomma => '̔◌̔',
      Gdk::KEY_dead_acute => '◌́',
      Gdk::KEY_dead_circumflex => '◌̂',
      Gdk::KEY_dead_tilde => '◌̃',
      Gdk::KEY_dead_macron => '◌̄',
      Gdk::KEY_dead_breve => '◌̆',
      Gdk::KEY_dead_abovedot => '◌̇',
      Gdk::KEY_dead_diaeresis => '◌̈',
      Gdk::KEY_dead_abovering => '◌̊',
      Gdk::KEY_dead_doubleacute => '◌̋',
      Gdk::KEY_dead_caron => '◌̌',
      Gdk::KEY_dead_cedilla => '◌̧',
      Gdk::KEY_dead_ogonek => '◌̨',
      Gdk::KEY_dead_belowdot => '◌̣',
      Gdk::KEY_dead_hook => '◌̉',
      Gdk::KEY_dead_horn => '◌̛',
      Gdk::KEY_dead_stroke => '◌̵ ',
      Gdk::KEY_dead_hamza => 'ء',
      Gdk::KEY_horizconnector => '',
      Gdk::KEY_dead_belowcomma => '◌̦',
      Gdk::KEY_dead_iota => '◌ͅ',
      Gdk::KEY_dead_doublegrave => '◌̏',
      Gdk::KEY_dead_belowring => '◌̥',
      Gdk::KEY_dead_belowmacron => '◌̱',
      Gdk::KEY_dead_belowcircumflex => '◌̭',
      Gdk::KEY_dead_belowtilde => '◌̰',
      Gdk::KEY_dead_belowbreve => '◌̮',
      Gdk::KEY_dead_belowdiaeresis => '◌̤',
      Gdk::KEY_dead_lowline => '◌̲',
      Gdk::KEY_dead_aboveverticalline => '◌̍ ',
      Gdk::KEY_dead_belowverticalline => '◌̩',
      Gdk::KEY_dead_longsolidusoverlay => '◌̸ ',
      Gdk::KEY_dead_voiced_sound => '◌゙',
      Gdk::KEY_dead_a => '◌ͣ',
      Gdk::KEY_dead_e => '◌ͤ',
      Gdk::KEY_dead_i => '◌ͥ',
      Gdk::KEY_dead_o => '◌ͦ',
      Gdk::KEY_dead_u => '◌ͧ',
      Gdk::KEY_dead_small_schwa => '◌ᷪ',
      Gdk::KEY_dead_greek => 'a→α',
      Gdk::KEY_dead_currency => 'e→€',
      Gdk::KEY_Multi_key => '⎄',
      Gdk::KEY_ISO_Enter => '⏎',
      Gdk::KEY_Return => '⏎',
      Gdk::KEY_Shift_L => '⬆',
      Gdk::KEY_Shift_R => '⬆',
      Gdk::KEY_Caps_Lock => '',
      Gdk::KEY_Tab => '⭾',
      Gdk::KEY_ISO_Left_Tab => '⭰',
      Gdk::KEY_Alt_L => '',
      Gdk::KEY_Alt_R => '',
      Gdk::KEY_Super_L => '',
      Gdk::KEY_Super_R => '',
      Gdk::KEY_Control_L => '',
      Gdk::KEY_Control_R => '',
      Gdk::KEY_Meta_L => '',
      Gdk::KEY_Meta_R => '',
      Gdk::KEY_Menu => '',
      Gdk::KEY_VoidSymbol => '',
      Gdk::KEY_nobreakspace => '',
      Gdk::KEY_Left => '⇠',
      Gdk::KEY_Right => '⇢',
      Gdk::KEY_Up => '⇡',
      Gdk::KEY_Down => '⇣',
      Gdk::KEY_Escape => 'Esc',
      Gdk::KEY_Undo => '↶',
      Gdk::KEY_Redo => '↷'
    }.freeze

    signal_new('changed', GLib::Signal::RUN_LAST, nil, GLib::Type['void'])

    install_property(GLib::Param::String.new('name', 'Name', 'Layout name', nil, GLib::Param::READABLE))

    attr_reader :xkb_keymap, :group

    def initialize(xkb_keymap)
      super()
      @xkb_keymap = xkb_keymap
      @group = 0
    end

    def self.from_xkb_keymap(xkb_keymap)
      return nil if xkb_keymap.nil? || xkb_keymap.null?

      Xkb.xkb_keymap_ref(xkb_keymap)
      new(xkb_keymap)
    end

    def self.from_layout_name(name)
      keymap = Xkb.create_keymap_from_names(name)
      return nil if keymap.nil? || keymap.null?

      new(keymap)
    end

    def name
      Xkb.xkb_keymap_layout_get_name(@xkb_keymap, @group)
    end

    def group=(value)
      @group = value
      notify('name')
      signal_emit('changed')
    end

    def keycode_key(keycode)
      Xkb.xkb_keymap_key_get_name(@xkb_keymap, keycode)
    end

    def key_keycode(key)
      Xkb.xkb_keymap_key_by_name(@xkb_keymap, key)
    end

    def keyval(level, keycode)
      syms = Xkb.get_key_syms(@xkb_keymap, keycode, @group, level)
      syms.empty? ? 0 : syms.first
    end

    def key_label(level, key)
      keycode = key_keycode(key)
      keysym = keyval(level, keycode)
      return nil if keysym.zero?

      get_label_for_keysym(keysym)
    end

    private

    def get_label_for_keysym(keysym)
      return KEY_LABELS[keysym] if KEY_LABELS.key?(keysym)

      uc = Gdk.keyval_to_unicode(keysym)

      if uc != 0 && printable_char?(uc)
        [uc].pack('U')
      else
        nick = NOTABLE_CHARS[uc]
        return nick if nick

        name = Gdk.keyval_name(keysym)
        if name
          fixed_name = name.tr('_', ' ')
          if fixed_name.include?('ISO ')
            fixed_name.sub('ISO ', '')
          else
            fixed_name
          end
        else
          ''
        end
      end
    end

    def printable_char?(codepoint)
      return false if codepoint < 32 || codepoint == 127

      case codepoint
      when 0x00..0x1f, 0x7f..0x9f
        false
      else
        true
      end
    end
  end
end
