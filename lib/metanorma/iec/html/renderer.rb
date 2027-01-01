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

        # Presentation XML copies the legal statement into the foreword,
        # where IEC prints it, and keeps the original in the boilerplate.
        def render_boilerplate_section(doc)
          @legal_in_foreword =
            legal_in_foreword?(doc) ? doc.boilerplate&.legal_statement : nil
          super
        end

        def render_boilerplate_items(items)
          super unless @legal_in_foreword && items.equal?(@legal_in_foreword)
        end

        private

        def legal_in_foreword?(doc)
          Array(safe_attr(safe_attr(doc, :preface), :foreword))
            .flat_map { |foreword| Array(safe_attr(foreword, :subsection)) }
            .any? { |clause| clause.type == "boilerplate_legal" }
        end
      end
    end
  end
end
