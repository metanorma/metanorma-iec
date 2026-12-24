require "spec_helper"
require "metanorma"
require "tmpdir"
require "zip"

RSpec.describe Metanorma::Iec::Processor do
  let(:compiler) { Metanorma::Compile.new }
  let(:adapter) { IsoDoc::Iso::Docx::Adapter }
  let(:dir) { Dir.mktmpdir }
  let(:source) { File.join(dir, "doc1.adoc") }

  before do
    allow(adapter).to receive(:new).and_call_original
    File.write(source, <<~ADOC)
      = Document title
      Author
      :novalid:
      :no-isobib:

      == Scope

      Text.footnote:[A footnote here]
    ADOC
  end

  after { FileUtils.remove_entry(dir) }

  def footnotes
    Zip::File.open(File.join(dir, "doc1.docx")) do |zip|
      zip.read("word/footnotes.xml")
    end
  end

  [%i[doc docx], %i[docx doc], [:doc], [:docx]].each do |formats|
    it "writes one DOCX for #{formats.join(',')}", :aggregate_failures do
      compiler.compile(source, type: "iec", extension_keys: formats,
                               install_fonts: false)
      expect(adapter).to have_received(:new).once
      expect(compiler.errors).to be_empty
      expect(footnotes).to include("A footnote here")
    end
  end
end
