require "spec_helper"

RSpec.describe Metanorma::Iec::Presentation::XMLConvert do
  def presentation(xml)
    conv = described_class.new({})
    repeated = nil
    allow(conv).to receive(:repeat_id_validate).and_wrap_original do |m, doc|
      ids = doc.xpath("//*[@id]").map { |x| x["id"] }
      repeated = ids.select { |id| ids.count(id) > 1 }.uniq
      m.call(doc)
    end
    [conv.convert("test", xml, true), repeated]
  end

  it "copies the legal text to the foreword without repeating its ids" do
    xml, repeated = presentation(<<~XML)
      <metanorma xmlns="https://www.metanorma.org/ns/standoc">
        <boilerplate><legal-statement>
          <clause id="L"><p id="P">All rights reserved</p></clause>
        </legal-statement></boilerplate>
        <preface><foreword id="F"><title>Foreword</title><p id="A">Text</p></foreword></preface>
      </metanorma>
    XML
    expect(xml.scan("All rights reserved").size).to eq 2
    expect(repeated).to eq []
  end

  it "closes the obligation of an annex title" do
    xml, = presentation(<<~XML)
      <metanorma xmlns="https://www.metanorma.org/ns/standoc">
        <annex id="A" obligation="normative"><title>Tests</title></annex>
      </metanorma>
    XML
    expect(xml).to include %(<span class="fmt-obligation">(normative)</span>)
  end
end
