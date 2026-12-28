require "spec_helper"
require "metanorma/iec/docx"
require_relative "../../../support/docx_helper"

RSpec.describe Metanorma::Iec::Docx::Adapter do
  include DocxHelper

  def formulae_xml
    <<~INPUT
          <iso-standard xmlns="http://riboseinc.com/isoxml">
          <preface><foreword displayorder="1"><fmt-title id="_">FOREWORD</fmt-title>
          <formula id="_be9158af-7e93-4ee2-90c5-26d31c181934" unnumbered="true">
        <fmt-stem type="AsciiMath">r = 1 %</fmt-stem>
      <dl id="_e4fe94fe-1cde-49d9-b1ad-743293b7e21d">
        <dt>
          <fmt-stem type="AsciiMath">r</fmt-stem>
        </dt>
        <dd>
          <p id="_1b99995d-ff03-40f5-8f2e-ab9665a69b77">is the repeatability limit.</p>
        </dd>
      </dl>
          <note id="_83083c7a-6c85-43db-a9fa-4d8edd0c9fc0">
          <fmt-name id="_">NOTE<tab/></fmt-name>
        <p id="_511aaa98-4116-42af-8e5b-c87cdf5bfdc8">[durationUnits] is essentially a duration statement without the "P" prefix. "P" is unnecessary because between "G" and "U" duration is always expressed.</p>
      </note>
          </formula>
          <formula id="_be9158af-7e93-4ee2-90c5-26d31c181935"><fmt-name id="_">(1)</fmt-name>
        <fmt-stem type="AsciiMath">r = 1 %</fmt-stem>
        </formula>
          </foreword></preface>
          </iso-standard>
    INPUT
  end

  def check_formula_key_and_note(doc)
    expect(docx_paragraphs(doc, "Tablebody"))
      .to eq(["r", "is the repeatability limit."])
    expect(docx_paragraphs(doc, "Note").first)
      .to start_with("NOTE[durationUnits] is essentially a duration statement")
  end

  it "processes formulae (Word)", :aggregate_failures do
    doc = docx_part(formulae_xml)
    expect(docx_paragraphs(doc, "Formula")).to eq(["r = 1 %", "r = 1 %(1)"])
    check_formula_key_and_note(doc)
  end
end
