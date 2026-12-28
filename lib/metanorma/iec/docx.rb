# frozen_string_literal: true

require "isodoc/iso/docx"

module Metanorma
  module Iec
    module Docx
      # The Asciidoctor output hook supplies an IsoDoc filename, optional
      # presentation XML and a .doc destination. The adapter uses the
      # destination extension to choose between MHTML and DOCX.
      class Converter
        def convert(filename, xml = nil, _debug = nil, output = nil)
          output ||= "#{filename.sub(/(?:\.presentation)?\.xml\z/i, '')}.docx"
          xml ||= File.read(filename, encoding: "UTF-8")
          xml = xml.to_xml if xml.respond_to?(:to_xml)
          Adapter.new.convert(xml, output.sub(/\.doc\z/i, ".docx"))
        end
      end

      # IEC presentation XML puts a title block, as plain paragraphs, ahead of
      # the foreword. The ISO preface model has no paragraphs.
      class Preface < Metanorma::Iso::Document::Sections::IsoPreface
        attribute :p, Metanorma::Document::Components::Paragraphs::ParagraphBlock,
                  collection: true

        xml do
          element "preface"
          ordered
          map_element "p", to: :p
        end
      end

      class Root < Metanorma::Iso::Document::Root
        attribute :preface, Preface
      end

      # Keep the ISO adapter's document rendering and template relationships.
      # IEC puts the copyright and PAGE field together in the running header.
      class Adapter < IsoDoc::Iso::Docx::Adapter
        private

        # Parses into the IEC root itself: released metanorma-iso adapters
        # do not ask root_class and read the ISO root.
        def parse_xml(source)
          parse_model_with_ordering(root_class, flatten_number_stems(source))
        end

        def root_class
          Root
        end

        def visit_root(model, doc)
          renderer = HeaderFooterRenderer.new(@resolver, model.bibdata)
          @section_manager = SectionManager.new(@resolver, renderer)
          super
        end

        def build_zone_renderers
          super
          titles = TitleBlockRenderer.new(resolver: @resolver,
                                          inline_renderer: @inline_renderer)
          @middle_title_renderer = titles
          @preface_renderer = new_renderer(PrefaceRenderer, titles: titles)
        end
      end

      # The IEC titles as the presentation XML words them, in capitals and
      # centered: ahead of the foreword and ahead of the first clause.
      class TitleBlockRenderer
        TITLE_CLASS = /\AzzSTDTitle\d?\z/

        def initialize(resolver:, inline_renderer:)
          @resolver = resolver
          @inline_renderer = inline_renderer
        end

        # Stands in for the ISO middle title.
        def render(model, doc)
          render_paragraphs(model.sections, doc)
        end

        def render_paragraphs(container, doc)
          titles = Array(container&.p).select do |paragraph|
            TITLE_CLASS.match?(paragraph.class_attr.to_s)
          end
          titles.each { |paragraph| doc << title(paragraph) }
        end

        private

        def title(paragraph)
          para = Uniword::Builder::ParagraphBuilder.new
          para.style = @resolver.paragraph_style(:main_title1)
          para.align = "center"
          @inline_renderer.render(paragraph, para)
          para.build.runs.each do |run|
            Uniword::Builder::RunBuilder.new(run).caps
          end
          para
        end
      end

      class PrefaceRenderer < IsoDoc::Iso::Docx::PrefaceRenderer
        def initialize(titles:, **)
          super(**)
          @titles = titles
        end

        # The heading after the title block stays on its page: the heading
        # styles start a new one.
        def render(preface, doc)
          drawn = @titles.render_paragraphs(preface, doc)
          heading = doc.model.body.paragraphs.size
          super
          return if drawn.empty?

          doc.model.body.paragraphs[heading]&.properties
            &.page_break_before_wrapper =
            Uniword::Properties::PageBreakBefore.new(value: false)
        end
      end

      class SectionManager < IsoDoc::Iso::Docx::SectionManager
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

      class HeaderFooterRenderer < IsoDoc::Iso::Docx::HeaderFooterRenderer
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
          page = page_number_runs(IsoDoc::Iso::Docx::PageScheme.arabic)
          runs = [center_margin_tab, text_run("– "), *page, text_run(" –")]
          if parity == :even
            runs.push(right_margin_tab, text_run(@label))
          else
            runs.unshift(text_run(@label))
          end
        end

        def header_label(bib)
          return "" unless bib

          number = Array(bib.docidentifier)
            .find { |id| id.type == "ISO" }&.content
          [number, copyright_label(bib)].compact.join(" ")
        end

        def copyright_label(bib)
          year = Array(bib.copyright).first&.from
          copyright = [agency(bib), year].compact.join(":")
          "© #{copyright}" unless copyright.empty?
        end

        # As in Metadata#agency1, list the publishers with ISO first.
        def agency(bib)
          publishers = Array(bib.contributor).filter_map do |entry|
            next unless Array(entry.role).any? { |role| role.type == "publisher" }

            publisher_name(entry.organization)
          end
          return if publishers.empty?

          publishers.partition { |name| name == "ISO" }.flatten.join("/")
        end

        def publisher_name(org)
          return unless org

          name = Array(org.name).first&.content
          if name == "International Organization for Standardization"
            return "ISO"
          end

          org.abbreviation&.content || name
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
