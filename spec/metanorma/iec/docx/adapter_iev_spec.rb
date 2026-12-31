require "spec_helper"
require "metanorma/iec/docx"
require_relative "../../../support/docx_helper"

RSpec.describe Metanorma::Iec::Docx::Adapter do
  include DocxHelper

  let(:pres_output) do
    Metanorma::Iec::Presentation::XMLConvert.new(presxml_options)
      .convert("test", iev_xml, true)
  end

  def iev_xml
    <<~INPUT
              <iso-standard xmlns="http://riboseinc.com/isoxml">
              <bibdata type='standard'>
                 <docidentifier type='ISO'>IEC 60050-192 ED 1</docidentifier>
                 <docnumber>60050</docnumber>
          </bibdata>
          <sections>
          <clause id="_terms_and_definitions" obligation="normative" displayorder="1"><title>Terms and definitions</title>
          <terms id="_general" obligation="normative"><title>General</title>
      <term id="paddy1"><preferred><expression><name>paddy</name></expression></preferred>
      <definition><verbal-definition><p id="_eb29b35e-123e-4d1c-b50b-2714d41e747f">rice retaining its husk after threshing</p></verbal-definition></definition>
      <source status="modified">
        <origin bibitemid="ISO7301" type="inline" citeas="ISO 7301:2011"><locality type="clause"><referenceFrom>3.1</referenceFrom></locality>ISO 7301:2011, 3.1</origin>
          <modification>
          <p id="_e73a417d-ad39-417d-a4c8-20e4e2529489">The term "cargo rice" is shown as deprecated, and Note 1 to entry is not included here</p>
        </modification>
      </source></term>
      </terms>
      </clause>
      </sections>
      </iso-standard>
    INPUT
  end

  def expected_presentation_xml
    <<~OUTPUT
         <iso-standard xmlns='http://riboseinc.com/isoxml' type="presentation">
       <bibdata type='standard'>
         <docidentifier type='ISO'>IEC 60050-192 ED 1</docidentifier>
         <docnumber>60050</docnumber>
       </bibdata>
       #{PREFACE}</preface>
         <sections>
            <clause id="_" obligation="normative" displayorder="8">
               <title id="_">Terms and definitions</title>
               <fmt-title depth="1" id="_">
                  <span class="fmt-caption-label">
                     <semx element="autonum" source="_">1</semx>
                  </span>
                  <span class="fmt-caption-delim">
                     <tab/>
                  </span>
                  <semx element="title" source="_">Terms and definitions</semx>
               </fmt-title>
               <fmt-xref-label>
                  <span class="fmt-element-name">Clause</span>
                  <semx element="autonum" source="_">1</semx>
               </fmt-xref-label>
               <terms id="_" obligation="normative">
                  <title id="_">General</title>
                  <fmt-title id="_">
                     <span class="fmt-caption-label">
                        <semx element="autonum" source="_">192-01</semx>
                     </span>
                     <span class="fmt-caption-delim"> </span>
                     <semx element="title" source="_">General</semx>
                  </fmt-title>
                  <fmt-xref-label>
                     <span class="fmt-element-name">Section</span>
                     <semx element="autonum" source="_">192-01</semx>
                  </fmt-xref-label>
                  <term id="paddy1">
                     <fmt-name id="_">
                        <span class="fmt-caption-label">
                           <semx element="autonum" source="_">192-01</semx>
                           <span class="fmt-autonum-delim">-</span>
                           <semx element="autonum" source="paddy1">01</semx>
                        </span>
                     </fmt-name>
                     <fmt-xref-label>
                        <semx element="autonum" source="_">192-01</semx>
                        <span class="fmt-autonum-delim">-</span>
                        <semx element="autonum" source="paddy1">01</semx>
                     </fmt-xref-label>
                     <preferred id="_">
                        <expression>
                           <name id="_">paddy</name>
                        </expression>
                     </preferred>
                     <fmt-preferred>
                        <p>
                           <semx element="preferred" source="_">
                              <strong>
                                 <semx element="expression/name" source="_">paddy</semx>
                              </strong>
                           </semx>
                        </p>
                     </fmt-preferred>
                     <definition id="_">
                        <verbal-definition>
                           <p original-id="_">rice retaining its husk after threshing</p>
                        </verbal-definition>
                     </definition>
                     <fmt-definition id="_">
                        <semx element="definition" source="_">
                           <p id="_">rice retaining its husk after threshing</p>
                        </semx>
                     </fmt-definition>
                     <source status="modified" id="_">
                        <origin bibitemid="ISO7301" type="inline" citeas="ISO 7301:2011">
                           <locality type="clause">
                              <referenceFrom>3.1</referenceFrom>
                           </locality>
                           ISO 7301:2011, 3.1
                        </origin>
                        <modification id="_">
                           <p id="_">The term "cargo rice" is shown as deprecated, and Note 1 to entry is not included here</p>
                        </modification>
                     </source>
                     <fmt-termsource status="modified">
                        SOURCE:
                        <semx element="source" source="_">
                           <origin bibitemid="ISO7301" type="inline" citeas="ISO 7301:2011" id="_">
                              <locality type="clause">
                                 <referenceFrom>3.1</referenceFrom>
                              </locality>
                              ISO 7301:2011, 3.1
                           </origin>
                           <semx element="origin" source="_">
                              <fmt-origin bibitemid="ISO7301" type="inline" citeas="ISO 7301:2011">
                                 <locality type="clause">
                                    <referenceFrom>3.1</referenceFrom>
                                 </locality>
                                 ISO 7301:2011, 3.1
                              </fmt-origin>
                           </semx>
                           , modified —
                           <semx element="modification" source="_">The term "cargo rice" is shown as deprecated, and Note 1 to entry is not included here</semx>
                        </semx>
                     </fmt-termsource>
                  </term>
               </terms>
            </clause>
         </sections>
      </iso-standard>
    OUTPUT
  end

  def check_term_labels(doc)
    expect(docx_paragraphs(doc, "TOC2").first).to start_with("192-01 General")
    expect(docx_paragraphs(doc, "TermNum")).to eq(["192-01-01"])
    expect(docx_paragraphs(doc, "Terms")).to eq(["paddy"])
  end

  def check_definition_and_source(doc)
    expect(docx_paragraphs(doc, "Definition"))
      .to eq(["rice retaining its husk after threshing"])
    expect(docx_paragraphs(doc, "Source").first)
      .to include("ISO 7301:2011, 3.1", "modified", "cargo rice")
  end

  def without_localized_strings(xml)
    xml.sub(%r{<localized-strings>.*</localized-strings>}m, "")
  end

  it "renders term reference labels in DOCX", :aggregate_failures do
    expect(strip_guid(without_localized_strings(pres_output)))
      .to be_xml_equivalent_to expected_presentation_xml
    doc = docx_part(pres_output)
    check_term_labels(doc)
    check_definition_and_source(doc)
  end
end
