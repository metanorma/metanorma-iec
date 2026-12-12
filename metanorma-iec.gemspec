# coding: utf-8

lib = File.expand_path("lib", __dir__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require "metanorma/iec/version"

Gem::Specification.new do |spec|
  spec.name          = "metanorma-iec"
  spec.version       = Metanorma::Iec::VERSION
  spec.authors       = ["Ribose Inc."]
  spec.email         = ["open.source@ribose.com"]

  spec.summary       = "metanorma-iec lets you write IEC standards "\
                       "in AsciiDoc."
  spec.description   = <<~DESCRIPTION
    metanorma-iec lets you write IEC standards in AsciiDoc syntax.

    This gem is in active development.
  DESCRIPTION

  spec.homepage      = "https://github.com/metanorma/metanorma-iec"
  spec.license       = "BSD-2-Clause"

  spec.bindir        = "bin"
  spec.require_paths = ["lib"]
  spec.files         = `git ls-files -z`.split("\x0").reject do |f|
    f.match(%r{^(test|spec|features|bin|.github)/}) \
    || f.match(%r{Rakefile|bin/rspec})
  end
  spec.test_files = `git ls-files -- {spec}/*`.split("\n")
  spec.required_ruby_version = Gem::Requirement.new(">= 3.3.0")

  spec.add_dependency "metanorma-iso", "~> 3.5.32" # the shared STS engine line (metanorma-iso#1760)
  spec.add_dependency "metanorma-document", "~> 0.5.17" # fn-spacing + xref-label engine fixes (metanorma-document#202)
  spec.add_dependency "ladl", "~> 0.1"
  spec.add_dependency "metanorma", "~> 3.0.1"
  spec.add_dependency "metanorma-plugin-glossarist", "~> 0.5"
  spec.add_dependency "metanorma-plugin-lutaml", "~> 0.7", ">= 0.7.74"
  spec.add_dependency "metanorma-plugin-plantuml", "~> 1.0.0"
  spec.add_dependency "pubid", "~> 2.0.3"
  # spec.metadata["rubygems_mfa_required"] = "true"
end
