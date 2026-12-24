# frozen_string_literal: true

require "isodoc/iso/docx"

module IsoDoc
  module Iec
    module Docx
      # Keep the ISO adapter's document rendering and template relationships.
      # IEC puts the copyright and PAGE field together in the running header.
      class Adapter < Iso::Docx::Adapter
        private

        def visit_root(model, doc)
          renderer = HeaderFooterRenderer.new(@resolver, model.bibdata)
          @section_manager = SectionManager.new(@resolver, renderer)
          super
        end
      end

      class SectionManager < Iso::Docx::SectionManager
        # WordSection1 uses the same running lines as the front matter.
        def insert_cover_section(doc)
          section = build_section(margins: COVER_MARGINS)
          refs = @template_references.fetch(:front, DEFAULT_REFERENCES[:front])
          add_header_footer_refs(section, refs)
          append_section_paragraph(doc, section)
        end

        private

        # IEC numbers pages continuously in decimal across section breaks.
        def build_section(margins:, **)
          super(margins: margins)
        end
      end

      class HeaderFooterRenderer < Iso::Docx::HeaderFooterRenderer
        def initialize(resolver, bibdata)
          super(resolver)
          @label = header_label(bibdata)
        end

        def render_header(content, _text, parity: :odd)
          style = @resolver.paragraph_style(:header_centered)
          paragraph = styled_paragraph(style)
          align(paragraph, "left")
          paragraph.runs.concat(header_runs(parity))
          content.paragraphs.replace([paragraph])
        end

        def render_footer(content, _text, **)
          content.paragraphs.replace([Uniword::Wordprocessingml::Paragraph.new])
        end

        private

        def header_runs(parity)
          page = page_number_runs(Iso::Docx::PageScheme.arabic)
          runs = [center_margin_tab, text_run("– "), *page, text_run(" –")]
          if parity == :even
            runs.push(right_margin_tab, text_run(@label))
          else
            runs.unshift(text_run(@label))
          end
        end

        def header_label(bib)
          return "" unless bib

          number = bib.doc_identifier.find { |id| id.type == "ISO" }&.value
          [number, copyright_label(bib)].compact.join(" ")
        end

        def copyright_label(bib)
          year = bib.copyright.first&.from&.content
          copyright = [agency(bib), year].compact.join(":")
          "© #{copyright}" unless copyright.empty?
        end

        # As in Metadata#agency1, list the publishers with ISO first.
        def agency(bib)
          publishers = bib.contributor.filter_map do |entry|
            next unless entry.role.any? { |role| role.type == "publisher" }

            publisher_name(entry.organization)
          end
          return if publishers.empty?

          publishers.partition { |name| name == "ISO" }.flatten.join("/")
        end

        def publisher_name(org)
          return unless org

          name = org.name.first&.content&.join
          if name == "International Organization for Standardization"
            return "ISO"
          end

          org.abbreviation || name
        end

        def text_run(text)
          Uniword::Wordprocessingml::Run.new(text: text)
        end

        def center_margin_tab
          Uniword::Wordprocessingml::Run.new(
            position_tab: Uniword::Wordprocessingml::PositionTab.new(
              relative_to: "margin", alignment: "center", leader: "none",
            ),
          )
        end
      end
    end
  end
end
