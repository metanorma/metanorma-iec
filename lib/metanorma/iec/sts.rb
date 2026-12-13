# frozen_string_literal: true

require "kaleidl"
require "metanorma/iec/sts/profile"

module Metanorma
  module Iec
    module Sts
      autoload :Profile, "metanorma/iec/sts/profile"

      LABEL_STYLE = File.expand_path("ladl/iec_label_style.lml", __dir__).freeze

      def self.label_profile
        ::Kaleidl.load_profile(LABEL_STYLE)
      end

      def self.convert(input)
        Metanorma::Document::Sts.convert(input, profile: Profile.instance)
      end

      def self.convert_to_model(input)
        Metanorma::Document::Sts.convert_to_model(input, profile: Profile.instance)
      end

      def self.validate(input)
        Metanorma::Document::Sts.validate(input, profile: Profile.instance)
      end

      def self.render_html(input, **)
        Metanorma::Document::Sts.render_html(input, profile: Profile.instance, **)
      end
    end
  end
end
