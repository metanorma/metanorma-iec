require "metanorma/presentation"
require_relative "metadata"
require_relative "xref"
require_relative "../i18n"

module Metanorma
  module Iec
    module Presentation
    module Init
      def metadata_init(lang, script, locale, labels)
        @meta = Metadata.new(lang, script, locale, labels)
      end

      def xref_init(lang, script, _klass, labels, options)
        host = XrefHost.new(language: lang, script: script)
        @xrefs = Xref.new(lang, script, host, labels, options)
      end

      def i18n_init(lang, script, locale, i18nyaml = nil)
        @i18n = Metanorma::Iec::I18n.new(lang, script, locale: locale,
                                         i18nyaml: i18nyaml || @i18nyaml)
      end

      def bibrenderer
        require_relative "../citation_style"

        Metanorma::Iec::CitationStyle
          .new(options.merge(language: @lang, script: @script,
                             i18nhash: @i18n.get))
      end

      def convert1(docxml, filename, dir)
        id = docxml&.at(ns("//bibdata/docnumber"))&.text
        @is_iev = id == "60050"
        super
      end

      def annotate_docid?(_id)
        false
      end
    end

    # Presentation XML also calls #info on the xref host for IEC metadata.
    class XrefHost < Metanorma::Presentation::Convert
      include Metanorma::Iso::Presentation::Init
      include Init
    end
  end
end
end
