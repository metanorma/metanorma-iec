source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}" }

gemspec

# The mxg stack: the metanorma gems this branch works with are carried as
# one PR per repository, cross-linked — the set is listed in
# metanorma/mxg (MXG-STACK.md). Nothing is released for it.
gem "metanorma", github: "metanorma/metanorma", branch: "feat/mxg-stack"
gem "metanorma-iso", github: "metanorma/metanorma-iso",
    branch: "feat/ceradoc-metadata-front-end"
gem "metanorma-core", github: "metanorma/metanorma-core",
    branch: "feat/flavor-table"
gem "metanorma-plugin-lutaml", github: "metanorma/metanorma-plugin-lutaml",
    branch: "main"
gem "metanorma-utils", "~> 2.0"
gem "metanorma-standoc", "~> 3.5.1.pre.alpha"
gem "metanorma-document", "~> 0.5.2.pre.alpha"
gem "isodoc", "~> 3.7.4.pre.alpha"
gem "relaton", "~> 3.0"
gem "relaton-cli", "~> 3.0"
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
  gem "sassc-embedded", "~> 1"
  gem "simplecov", "~> 0.15"
end

eval_gemfile("Gemfile.devel") rescue nil
