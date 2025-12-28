# frozen_string_literal: true

# Copyright (C) 2023 Red Hat, Inc.
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Ruby GTK4 port of Tecla - Keyboard Layout Viewer

require 'gtk4'
require 'libadwaita'

require_relative 'tecla/version'
require_relative 'tecla/xkb'
require_relative 'tecla/pc105_layout'
require_relative 'tecla/model'
require_relative 'tecla/key'
require_relative 'tecla/view'
require_relative 'tecla/keymap_observer'
require_relative 'tecla/application'

module Tecla
  APP_ID = 'org.gnome.Tecla'
end
