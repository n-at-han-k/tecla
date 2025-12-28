# frozen_string_literal: true

# Copyright (C) 2023 Red Hat, Inc.
# SPDX-License-Identifier: GPL-2.0-or-later
#
# PC105 keyboard layout definition

module Tecla
  LayoutKey = Struct.new(:name, :width, :height, keyword_init: true) do
    def initialize(name: nil, width: 1.0, height: 1.0)
      super(name: name, width: width, height: height)
    end
  end

  PC105_LAYOUT = [
    # Row 0 - Number row
    [
      LayoutKey.new(name: 'TLDE'),
      LayoutKey.new(name: 'AE01'),
      LayoutKey.new(name: 'AE02'),
      LayoutKey.new(name: 'AE03'),
      LayoutKey.new(name: 'AE04'),
      LayoutKey.new(name: 'AE05'),
      LayoutKey.new(name: 'AE06'),
      LayoutKey.new(name: 'AE07'),
      LayoutKey.new(name: 'AE08'),
      LayoutKey.new(name: 'AE09'),
      LayoutKey.new(name: 'AE10'),
      LayoutKey.new(name: 'AE11'),
      LayoutKey.new(name: 'AE12'),
      LayoutKey.new(name: 'BKSP', width: 2.0)
    ],
    # Row 1 - QWERTY row
    [
      LayoutKey.new(name: 'TAB', width: 1.5),
      LayoutKey.new(name: 'AD01'),
      LayoutKey.new(name: 'AD02'),
      LayoutKey.new(name: 'AD03'),
      LayoutKey.new(name: 'AD04'),
      LayoutKey.new(name: 'AD05'),
      LayoutKey.new(name: 'AD06'),
      LayoutKey.new(name: 'AD07'),
      LayoutKey.new(name: 'AD08'),
      LayoutKey.new(name: 'AD09'),
      LayoutKey.new(name: 'AD10'),
      LayoutKey.new(name: 'AD11'),
      LayoutKey.new(name: 'AD12'),
      LayoutKey.new(name: 'RTRN', width: 1.5)
    ],
    # Row 2 - ASDF row
    [
      LayoutKey.new(name: 'CAPS', width: 1.75),
      LayoutKey.new(name: 'AC01'),
      LayoutKey.new(name: 'AC02'),
      LayoutKey.new(name: 'AC03'),
      LayoutKey.new(name: 'AC04'),
      LayoutKey.new(name: 'AC05'),
      LayoutKey.new(name: 'AC06'),
      LayoutKey.new(name: 'AC07'),
      LayoutKey.new(name: 'AC08'),
      LayoutKey.new(name: 'AC09'),
      LayoutKey.new(name: 'AC10'),
      LayoutKey.new(name: 'AC11'),
      LayoutKey.new(name: 'BKSL'),
      LayoutKey.new(name: 'RTRN', width: 1.25, height: -2.0)
    ],
    # Row 3 - ZXCV row
    [
      LayoutKey.new(name: 'LFSH', width: 1.5),
      LayoutKey.new(name: 'LSGT'),
      LayoutKey.new(name: 'AB01'),
      LayoutKey.new(name: 'AB02'),
      LayoutKey.new(name: 'AB03'),
      LayoutKey.new(name: 'AB04'),
      LayoutKey.new(name: 'AB05'),
      LayoutKey.new(name: 'AB06'),
      LayoutKey.new(name: 'AB07'),
      LayoutKey.new(name: 'AB08'),
      LayoutKey.new(name: 'AB09'),
      LayoutKey.new(name: 'AB10'),
      LayoutKey.new(name: 'RTSH', width: 2.5)
    ],
    # Row 4 - Bottom row
    [
      LayoutKey.new(name: 'LCTL', width: 1.25),
      LayoutKey.new(name: 'LWIN', width: 1.25),
      LayoutKey.new(name: 'ALT', width: 1.25),
      LayoutKey.new(name: 'SPCE', width: 6.25),
      LayoutKey.new(name: 'RALT', width: 1.25),
      LayoutKey.new(name: 'RWIN', width: 1.25),
      LayoutKey.new(name: 'COMP', width: 1.25),
      LayoutKey.new(name: 'RCTL', width: 1.25)
    ]
  ].freeze
end
