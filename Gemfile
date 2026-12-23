source "https://rubygems.org"

gemspec

# Metanorma::Docx is not in a metanorma release yet (3.6.14 lacks it);
# the gemspec must require the first release that ships it.
gem "metanorma", github: "metanorma/metanorma", branch: "main"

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
