require "spec_helper"
require "metanorma"
require "metanorma/iec/docx"
require "tmpdir"
require "zip"

RSpec.describe Metanorma::Iec::Docx::Adapter do
  let(:compiler) { Metanorma::Compile.new }
  let(:adapter) { described_class }
  let(:dir) { Dir.mktmpdir }
  let(:source) { File.join(dir, "doc1.adoc") }
  let(:output) { File.join(dir, "doc1.docx") }

  before do
    hide_const("IsoDoc::Iso::WordConvert")
    File.write(source, <<~ADOC)
      = Document title
      Author
      :docnumber: 1000
      :docstage: 60
      :docsubstage: 60
      :copyright-year: 2023
      :novalid:
      :no-isobib:

      == Scope

      Text.footnote:[A footnote here]
    ADOC
  end

  after { FileUtils.remove_entry(dir) }

  def compile(formats)
    compiler.compile(source, type: "iec", extension_keys: formats,
                             install_fonts: false)
  end

  def footnotes
    Zip::File.open(output) do |zip|
      zip.read("word/footnotes.xml")
    end
  end

  [%i[doc docx], %i[docx doc], [:doc], [:docx]].each do |formats|
    it "writes one DOCX for #{formats.join(',')}", :aggregate_failures do
      allow(adapter).to receive(:new).and_call_original
      compile(formats)
      expect(adapter).to have_received(:new).once
      expect(compiler.errors).to be_empty
      expect(footnotes).to include("A footnote here")
    end
  end

  def part(zip, name)
    Nokogiri::XML(zip.read("word/#{name}"), &:strict)
  end

  def related_part(zip, section, kind, parity)
    ref = section.at_xpath("w:#{kind}Reference[@w:type='#{parity}']")
    rels = part(zip, "_rels/document.xml.rels").remove_namespaces!
    rel = rels.at_xpath("//Relationship[@Id='#{ref['r:id']}']")
    part(zip, rel["Target"])
  end

  def header_line(parity)
    label = "IEC 1000:2023 © IEC:2023"
    page = ["– ", " PAGE ", " –"]
    parity == "even" ? [*page, label] : [label, *page]
  end

  def check_header(header, parity)
    expect(header.xpath("//w:t|//w:instrText").map(&:text))
      .to eq(header_line(parity))
    check_page_field(header)
    tabs = parity == "even" ? %w[center right] : %w[center]
    expect(header.xpath("//w:ptab/@w:alignment").map(&:text)).to eq(tabs)
  end

  def check_page_field(header)
    expect(header.xpath("//w:instrText").text.strip).to eq("PAGE")
    expect(header.xpath("//w:fldChar/@w:fldCharType").map(&:text))
      .to eq(%w[begin separate end])
  end

  def check_section(zip, section)
    expect(section.at_xpath("w:pgNumType")).to be_nil
    %w[default even].each do |parity|
      check_header(related_part(zip, section, "header", parity), parity)
      footer = related_part(zip, section, "footer", parity)
      expect(footer.xpath("//w:t|//w:instrText|//w:drawing")).to be_empty
    end
  end

  def check_sections(zip)
    settings = part(zip, "settings.xml")
    expect(settings.at_xpath("//w:evenAndOddHeaders")).not_to be_nil
    sections = part(zip, "document.xml").xpath("//w:sectPr")
    expect(sections.size).to eq(3)
    sections.each { |section| check_section(zip, section) }
  end

  it "keeps the IEC running headers and blank footers", :aggregate_failures do
    compile([:doc])
    expect(compiler.errors).to be_empty
    Zip::File.open(output) { |zip| check_sections(zip) }
  end
end
