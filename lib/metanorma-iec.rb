require "asciidoctor" unless defined? Asciidoctor::Converter
require_relative "metanorma/iec/converter"
require_relative "metanorma/iec/cleanup"
require_relative "metanorma/iec/validate"
require_relative "metanorma/iec/version"
require "metanorma/iec/pdf_convert"
require "metanorma/iec/presentation/presentation_xml_convert"
require "metanorma/iec/presentation/metadata"
require "metanorma/iec/presentation/xref"
require "metanorma-core"

if defined? Metanorma::Registry
  require_relative "metanorma/iec"
  Metanorma::Registry.instance.register(Metanorma::Iec::Processor)
end

