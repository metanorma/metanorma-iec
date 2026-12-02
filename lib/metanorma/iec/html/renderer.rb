# frozen_string_literal: true

module Metanorma
  module Iec
    module Html
      # IEC documents render iso-style; the IEC root uses the ISO
      # section classes the parent renderer already registers. The IEC
      # root needs exact-class dispatch and its own theme selection.
      class Renderer < Metanorma::Iso::Html::Renderer
        register_render "Metanorma::Iec::Document::Root", :render_document

        def resolve_theme
          return load_theme_override(@theme_override) if @theme_override

          Metanorma::Html::Theme.load(:iec)
        end
      end
    end
  end
end
