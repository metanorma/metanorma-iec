# frozen_string_literal: true

require "metanorma/iso/i18n"

module Metanorma
  module Iec
    class I18n < Metanorma::Iso::I18n
      def load_file(fname)
        f = File.join(__dir__, "i18n", fname)
        File.exist?(f) ? YAML.load_file(f) : {}
      end

      def load_yaml1(lang, script)
        y = load_file("i18n-#{yaml_lang(lang, script)}.yaml")
        y.empty? ? load_file("i18n-en.yaml").merge(super) : super.deep_merge(y)
      end
    end
  end
end
