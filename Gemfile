source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}" }

gemspec
# The CitationStyle facade (lib/metanorma/iec/citation_style.rb) serves
# from relaton's consolidated copy: require "relaton/render" resolves to
# the relaton gem itself, and the retired standalone relaton-render gem
# must NOT be in the bundle - its lib/relaton/render.rb shadows the
# consolidated one without defining Relaton::Render::Unrenderable, which
# the validate lane requires.

# TEMPORARY: cross-PR branch pins so CI can resolve the in-flight
# metanorma-standoc namespace rename (Metanorma::Standoc::Document)
# and the pubid-2 / relaton-bib 2.2 / metanorma-document 0.5 chain.
# Revert each pin once the corresponding PR merges:
#   - https://github.com/metanorma/metanorma-standoc/pull/1232
#   - https://github.com/metanorma/metanorma-document/pull/45
gem "metanorma-plugin-lutaml", github: "metanorma/metanorma-plugin-lutaml", branch: "main" # LutamlDataPreprocessor, unreleased
gem "metanorma-utils", "~> 2.0" # GcBudget
# relaton's VERSION is the cache grammar_hash and it ships the ITU scraper.
# pubid resolves from the gemspec (~> 2.0.0.pre.alpha); the IEC
# house-style language join (pubid#491/#492) needs >= 2.0.0.pre.alpha.27

gem "metanorma-core", "~> 0.2.7" # published flavor/taste table (metanorma-core#18)
gem "metanorma-iso", github: "metanorma/metanorma-iso", branch: "fix/iso-sts-label-gaps"

# kaleidl loads the LADL label-style profile carried as data under lib/
# (metanorma-document#215 item 5); dev-bundle test dependency only
gem "kaleidl", "~> 0.1"

gem "metanorma-standoc", "~> 3.5.42"
gem "metanorma-document", "~> 0.5.15"
gem "isodoc", "~> 3.7.9"
gem "pubid", "~> 2.0"

group :development, :test do
  gem "canon", "~> 0.3"
  gem "iev", "~> 0.3.0"
  gem "rake", "~> 13.0"
  gem "rspec", "~> 3.6"
  gem "rubocop", "~> 1"
  gem "rubocop-performance"
  gem "rubocop-rake"
  gem "rubocop-rspec"
  gem "simplecov", "~> 0.15"
end

eval_gemfile("Gemfile.devel") rescue nil
