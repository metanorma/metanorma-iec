require "spec_helper"
require "metanorma/iec/docx"
require_relative "../../../support/docx_helper"

RSpec.describe Metanorma::Iec::Docx::Adapter do
  include DocxHelper

  def style_xml
    <<~INPUT
          <iso-standard xmlns="http://riboseinc.com/isoxml">
          <preface><foreword>
          <note>
        <p id="_f06fd0d1-a203-4f3d-a515-0bdba0f8d83f">These results are based on a study carried out on three different types of kernel.</p>
      </note>
          </foreword></preface>
          </iso-standard>
    INPUT
  end

  it "supplies Word styles for code, quotes and annexes", :aggregate_failures do
    styles = docx_part(style_xml, part: "styles")
    code = styles.at_xpath("//w:style[@w:styleId='Code']//w:rFonts")
    expect(code["w:ascii"]).to eq("Courier New")
    expect(styles.xpath("//w:style/@w:styleId").map(&:text))
      .to include("Code", "Disp-quotep", "ANNEX")
  end

  def example_xml
    <<~INPUT
          <iso-standard xmlns="http://riboseinc.com/isoxml">
          <preface><foreword displayorder="1"><fmt-title id="_">FOREWORD</fmt-title>
          <example id="samplecode">
          <fmt-name id="_">EXAMPLE</fmt-name>
        <p>Hello</p>
      </example>
          </foreword></preface>
          </iso-standard>
    INPUT
  end

  it "processes examples", :aggregate_failures do
    doc = docx_part(example_xml)
    expect(docx_paragraphs(doc, "ForewordTitle")).to eq(["FOREWORD"])
    expect(docx_paragraphs(doc, "Example")).to eq(["EXAMPLEHello"])
    expect(doc.at_xpath("//w:bookmarkStart/@w:name").text).to eq("samplecode")
  end

  def numbered_examples_xml
    <<~INPUT
          <iso-standard xmlns="http://riboseinc.com/isoxml">
          <preface><foreword displayorder="1"><fmt-title id="_">FOREWORD</fmt-title>
          <example id="samplecode">
          <fmt-name id="_">EXAMPLE 1</fmt-name>
        <p>Hello</p>
      </example>
          <example id="samplecode2">
          <fmt-name id="_">EXAMPLE 2</fmt-name>
        <p>Hello</p>
      </example>
          </foreword></preface>
          </iso-standard>
    INPUT
  end

  it "processes sequences of examples", :aggregate_failures do
    doc = docx_part(numbered_examples_xml)
    expect(docx_paragraphs(doc, "Example"))
      .to eq(["EXAMPLE 1Hello", "EXAMPLE 2Hello"])
    expect(doc.xpath("//w:bookmarkStart/@w:name").map(&:text))
      .to eq(%w[samplecode samplecode2])
  end
end
