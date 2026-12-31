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

        # The IEC stage line names the stage alone ("CD stage"), as the
        # isodoc title page did: the stage name's abbreviation carries the
        # deliverable as well ("CD IS"), and only its first word is shown.
        def render_coverpage(doc)
          html = super
          abbreviation = doc.bibdata&.cover_stage_abbreviation.to_s
          stage = abbreviation.split.first
          return html if stage.nil? || stage == abbreviation

          html.sub("<p>#{escape_html(abbreviation)} stage</p>",
                   "<p>#{escape_html(stage)} stage</p>")
        end
      end
    end
  end
end
