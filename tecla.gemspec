# frozen_string_literal: true

require_relative 'lib/tecla/version'

Gem::Specification.new do |spec|
  spec.name = 'tecla'
  spec.version = Tecla::VERSION
  spec.authors = ['Carlos Garnacho']
  spec.email = ['carlosg@gnome.org']

  spec.summary = 'Keyboard Layout Viewer'
  spec.description = 'A GNOME application that provides a visual keyboard layout viewer'
  spec.homepage = 'https://gitlab.gnome.org/GNOME/tecla'
  spec.license = 'GPL-2.0-or-later'
  spec.required_ruby_version = '>= 3.0.0'

  spec.metadata['homepage_uri'] = spec.homepage
  spec.metadata['source_code_uri'] = spec.homepage

  spec.files = Dir.glob('{bin,lib,data}/**/*') + %w[LICENSE README.md]
  spec.bindir = 'bin'
  spec.executables = ['tecla']
  spec.require_paths = ['lib']

  spec.add_dependency 'ffi', '~> 1.15'
  spec.add_dependency 'gtk4', '~> 4.2'
  spec.add_dependency 'libadwaita', '~> 1.0'
end
