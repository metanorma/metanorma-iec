require "spec_helper"
require "metanorma/iec/docx"
require_relative "../../../support/docx_helper"

RSpec.describe Metanorma::Iec::Docx::Adapter do
  include DocxHelper

  def note_xml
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

  it "generates Word output docs with null configuration" do
    doc = docx_part(note_xml)
    expect(docx_paragraphs(doc, "Note").first)
      .to include("a study carried out on three different types of kernel.")
  end

  it "reads Word input from a file", :aggregate_failures do
    doc = docx_part(nil, filename: "spec/assets/iso.xml")
    expect(doc.at_xpath("/w:document/w:body")).not_to be_nil
    expect(doc.xpath("//w:t").text)
      .to include("Specifications and test methods")
  end

  def term_xml
    <<~INPUT
              <iso-standard xmlns="http://riboseinc.com/isoxml">
          <sections>
          <terms id="_terms_and_definitions" obligation="normative" displayorder="1">
      <fmt-title id="_">1<tab/>Terms and Definitions</fmt-title>
      <term id="paddy1">
      <fmt-name id="_">1.1</fmt-name>
      <fmt-preferred><p>paddy</p></fmt-preferred>
      <fmt-definition id="_"><p id="_eb29b35e-123e-4d1c-b50b-2714d41e747f">rice retaining its husk after threshing</p></fmt-definition>
      <fmt-termsource status="modified">[SOURCE:
        <fmt-origin bibitemid="ISO7301" type="inline" citeas="ISO 7301:2011"><locality type="clause"><referenceFrom>3.1</referenceFrom></locality>ISO 7301:2011, 3.1</fmt-origin>, modified &#x2014; The term "cargo rice" is shown as deprecated, and Note 1 to entry is not included here]
      </fmt-termsource></term>
      </terms>
      </sections>
      </iso-standard>
    INPUT
  end

  def check_definition_and_source(doc)
    expect(docx_paragraphs(doc, "Definition"))
      .to eq(["rice retaining its husk after threshing"])
    source = '[SOURCE: ISO 7301:2011, 3.1, modified — The term "cargo rice" ' \
             "is shown as deprecated, and Note 1 to entry is not included here]"
    expect(docx_paragraphs(doc, "Source")).to eq([source])
  end

  it "renders term reference labels in DOCX", :aggregate_failures do
    doc = docx_part(term_xml)
    expect(docx_paragraphs(doc, "Heading1")).to eq(["1Terms and Definitions"])
    expect(docx_paragraphs(doc, "TermNum")).to eq(["1.1"])
    expect(docx_paragraphs(doc, "Terms")).to eq(["paddy"])
    check_definition_and_source(doc)
  end

  def annex_xml
    <<~INPUT
          <iso-standard xmlns="http://riboseinc.com/isoxml">
          <annex id="P" inline-header="false" obligation="normative" displayorder="1">
          <example id="_63112cbc-cde0-435f-9553-e0b8c4f5851c">
        <p id="_158d4efa-b1c9-4aec-b325-756de8e4c968">'1M', '01M', and '0001M' all describe the calendar month January.</p>
      </example>
      <example id="_63112cbc-cde0-435f-9553-e0b8c4f5851d">
        <p id="_158d4efa-b1c9-4aec-b325-756de8e4c969">'2M', '02M', and '0002M' all describe the calendar month February.</p>
      </example>
          </annex>
          </iso-standard>
    INPUT
  end

  it "keeps consecutive annex examples in separate Word paragraphs" do
    examples = [
      "'1M', '01M', and '0001M' all describe the calendar month January.",
      "'2M', '02M', and '0002M' all describe the calendar month February.",
    ]
    expect(docx_paragraphs(docx_part(annex_xml), "Example")).to eq(examples)
  end

  def code_table_xml
    <<~INPUT
          <iso-standard xmlns="http://riboseinc.com/isoxml">
              <annex id="P" inline-header="false" obligation="normative" displayorder="1">
          <sourcecode lang="ruby" id="A">puts "Hello, world."</sourcecode>
          <table id="samplecode">
          <tbody>
          <tr><td>
          <sourcecode lang="ruby" id="B">puts "Hello, world."</sourcecode>
          </td></tr>
          </tbody>
      </table>
          </annex>
          </iso-standard>
    INPUT
  end

  it "processes source code in tables (Word)", :aggregate_failures do
    doc = docx_part(code_table_xml)
    code = 'puts "Hello, world."'
    expect(docx_paragraphs(doc, "Code")).to eq([code, code])
    expect(doc.xpath("//w:tc//w:t").text).to eq(code)
  end
end
