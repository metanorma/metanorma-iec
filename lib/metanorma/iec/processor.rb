require "metanorma/processor"

module Metanorma
  module Iec
    class Processor < Metanorma::Processor
      def initialize # rubocop:disable Lint/MissingSuper
        @short = :iec
        @input_format = :asciidoc
        @asciidoctor_backend = :iec
      end

      def output_formats
        super.merge(
          html: "html",
          doc: "docx",
          docx: "docx",
          pdf: "pdf",
          sts: "sts.xml",
        )
      end

      def fonts_manifest
        {
          "Arial" => nil,
          "Times New Roman" => nil,
          "STIX Two Math" => nil,
          "Source Han Sans" => nil,
          "Source Han Sans Normal" => nil,
          "Courier New" => nil,
        }
      end

      def version
        "Metanorma::Iec #{Metanorma::Iec::VERSION}"
      end

      def use_presentation_xml(ext)
        return true if %i[sts doc docx].include?(ext)

        super
      end

      def output(isodoc_node, inname, outname, format, options = {})
        return if duplicate_doc_output?(format, options)

        options_preprocess(options)
        case format
        when :html
          fonts = { body: options[:bodyfont], header: options[:headerfont],
                    monospace: options[:monospacefont] }.compact
          Metanorma::Core::Isodoc.create(
            :iec, presxml: false, html_engine: :document,
                  lang: options[:language] || "en",
                  script: options[:script] || "Latn",
                  fonts: fonts.empty? ? nil : fonts
          ).convert(inname, isodoc_node, nil, outname)
        when :doc, :docx
          # Native DOCX through the ISO uniword adapter; :doc is another
          # name for :docx and also writes a .docx file.
          output_word(isodoc_node, inname, outname)
        when :pdf
          IsoDoc::Iec::PdfConvert.new(options)
            .convert(inname, isodoc_node, nil, outname)
        when :sts
          # Native metanorma-document STS transformer on the shared engine
          # (metanorma-iso#1760, metanorma-document#165 "iec via iso"); the
          # mnconvert leg (IsoDoc::Iso::StsConvert) is no longer used.
          File.write(outname, sts_xml(isodoc_node, inname), encoding: "utf-8")
        when :presentation
          IsoDoc::Iec::PresentationXMLConvert.new(options)
            .convert(inname, isodoc_node, nil, outname)
        else
          super
        end
      end

      private

      # Compile supplies the source filename and filters output_formats to
      # the requested jobs. Let :docx alone write their shared file. Direct
      # calls can carry the full list of supported formats from extract_options.
      def duplicate_doc_output?(format, options)
        format == :doc && options[:sourcefilename] &&
          options[:output_formats]&.key?(:docx)
      end

      # The sts and docx legs take presentation XML: a String when the
      # caller hands it over, otherwise the file path (isodoc_node nil).
      def presentation_xml_string(isodoc_node, inname)
        case isodoc_node
        when String then isodoc_node
        when nil then File.read(inname, encoding: "utf-8")
        else isodoc_node.to_xml
        end
      end

      # No IEC Word reference file exists, so the adapter's default
      # template carries the styles. A ".doc" outname is written as
      # ".docx": the adapter would otherwise save MHTML.
      def output_word(isodoc_node, inname, outname)
        require "isodoc/iec/docx"

        IsoDoc::Iec::Docx::Adapter.new
          .convert(presentation_xml_string(isodoc_node, inname),
                   docx_outname(outname))
      end

      def docx_outname(outname)
        return outname unless File.extname(outname).casecmp?(".doc")

        "#{outname.delete_suffix(File.extname(outname))}.docx"
      end

      def sts_xml(isodoc_node, inname)
        Metanorma::Iec::Sts.convert(presentation_xml_string(isodoc_node,
                                                            inname))
      end
    end
  end
end
