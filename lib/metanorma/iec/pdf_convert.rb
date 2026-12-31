require "metanorma/output"

module Metanorma
  module Iec

    # A {Converter} implementation that generates HTML output, and a document
    # schema encapsulation of the document for validation
    #
    class PdfConvert < ::Metanorma::Output::XslfoConvert
      def presentation_xml_converter
        Presentation::XMLConvert.new(language: @lang, script: @script)
      end

      def initialize(options)
        @libdir = File.expand_path("../../isodoc/iec", __dir__)
        super
      end

      def pdf_stylesheet(_docxml)
        "iec.international-standard.xsl"
      end
    end
  end
end
