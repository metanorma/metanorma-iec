# frozen_string_literal: true

require "tmpdir"
require "zip"

module DocxHelper
  def docx_part(xml, part: "document", filename: "test.presentation.xml")
    Dir.mktmpdir do |dir|
      converter = Asciidoctor.load("", backend: :iec).converter
      converter.doc_converter(nil).convert(filename, xml, false,
                                           File.join(dir, "test.doc"))
      Zip::File.open(File.join(dir, "test.docx")) do |zip|
        Nokogiri::XML(zip.read("word/#{part}.xml"), &:strict)
      end
    end
  end

  def docx_paragraphs(doc, style)
    doc.xpath("//w:p[w:pPr/w:pStyle/@w:val='#{style}']").map do |para|
      para.xpath(".//w:t|.//m:t").text.strip
    end
  end
end
