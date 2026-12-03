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
  spec.add_dependency "lutaml-model", ">= 0.8.182"
  spec.add_dependency "ladl", "~> 0.1"
  spec.add_dependency "metanorma-standoc", ">= 3.5.7", "< 3.5.34" # 3.5.34 splits complex ordered lists (spec/metanorma/lists_spec.rb:141)
  spec.add_dependency "pubid", "~> 2.0.3"

  spec.add_development_dependency "debug"
  spec.add_development_dependency "canon", "~> 0.3"
  spec.add_development_dependency "guard", "~> 2.14"
  spec.add_development_dependency "guard-rspec", "~> 4.7"
  spec.add_development_dependency "iev", "~> 0.3.0"
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rspec", "~> 3.6"
  spec.add_development_dependency "rubocop", "~> 1"
  spec.add_development_dependency "rubocop-performance"
  spec.add_development_dependency "sassc-embedded", "~> 1"
  spec.add_development_dependency "simplecov", "~> 0.15"
  spec.add_development_dependency "timecop", "~> 0.9"
  # spec.metadata["rubygems_mfa_required"] = "true"
end
