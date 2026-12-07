source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}" }

gemspec
# The CitationStyle facade (lib/metanorma/iec/citation_style.rb) serves
# from relaton's consolidated copy: require "relaton/render" resolves to
# the relaton gem itself, and the retired standalone relaton-render gem
# must NOT be in the bundle - its lib/relaton/render.rb shadows the
# consolidated one without defining Relaton::Render::Unrenderable, which
# the validate lane requires.

gem "metanorma-plugin-lutaml", github: "metanorma/metanorma-plugin-lutaml", branch: "main" # LutamlDataPreprocessor, unreleased
gem "metanorma-utils", "~> 2.0" # GcBudget
# relaton's VERSION is the cache grammar_hash and it ships the ITU scraper.
# pubid resolves from the gemspec (~> 2.0.0.pre.alpha); the IEC
# house-style language join (pubid#491/#492) needs >= 2.0.0.pre.alpha.27

gem "metanorma-core", "~> 0.2.7" # published flavor/taste table (metanorma-core#18)
gem "metanorma-iso", "~> 3.5.32"

# kaleidl loads the LADL label-style profile carried as data under lib/
# (metanorma-document#215 item 5); dev-bundle test dependency only
gem "kaleidl", "~> 0.1"

gem "metanorma-standoc", "~> 3.5.42"
gem "metanorma-document", "~> 0.5.15"
gem "isodoc", "~> 3.7.9"
gem "pubid", "~> 2.0"

# Native Collection consolidation is needed for bilingual title groups
# (lutaml-model#1174, released in 0.8.182).
gem "lutaml-model", ">= 0.8.182"

group :development do
  gem "rubocop-rake"
  gem "rubocop-rspec"
end

eval_gemfile("Gemfile.devel") rescue nil
