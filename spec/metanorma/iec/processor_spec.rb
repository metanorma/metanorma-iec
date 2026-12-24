require "spec_helper"

RSpec.describe Metanorma::Iec::Processor do
  subject(:processor) { described_class.new }

  it "routes sts output through presentation XML" do
    expect(processor.use_presentation_xml(:sts)).to be true
  end

  it "still writes :doc when called directly with all supported formats" do
    adapter = instance_spy(IsoDoc::Iso::Docx::Adapter)
    allow(IsoDoc::Iso::Docx::Adapter).to receive(:new).and_return(adapter)
    options = processor.extract_options(ASCIIDOC_BLANK_HDR)
    processor.output("<metanorma/>", "test.xml", "test.doc", :doc, options)
    expect(adapter).to have_received(:convert).with("<metanorma/>", "test.docx")
  end

  it "keeps the base presentation routing for every other format" do
    routing = (processor.output_formats.keys - [:sts]).to_h do |format|
      [format, processor.use_presentation_xml(format)]
    end

    enabled = routing.select { |_, presentation| presentation }.keys
    expect(enabled).to contain_exactly(:html, :doc, :docx, :pdf)
  end

  describe "#output sts leg" do
    let(:dir) { Dir.mktmpdir }
    let(:presentation) { File.join(dir, "doc.presentation.xml") }
    let(:output) { File.join(dir, "doc.sts.xml") }

    after { FileUtils.remove_entry(dir) }

    before do
      File.write(presentation, "<iec-standard/>")
      allow(Metanorma::Iec::Sts).to receive(:convert).and_return("<standard/>")
      allow(IsoDoc::Iso::StsConvert).to receive(:new)
      processor.output(nil, presentation, output, :sts)
    end

    it "passes the presentation XML to the native STS transformer" do
      expect(Metanorma::Iec::Sts).to have_received(:convert)
        .with("<iec-standard/>")
    end

    it "does not instantiate the mnconvert adapter" do
      expect(IsoDoc::Iso::StsConvert).not_to have_received(:new)
    end

    it "writes the transformed STS to the output file" do
      expect(File.read(output, encoding: "utf-8")).to eq("<standard/>")
    end
  end
end
