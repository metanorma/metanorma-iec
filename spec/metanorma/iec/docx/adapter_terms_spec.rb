require "spec_helper"
require "metanorma/iec/docx"
require_relative "../../../support/docx_helper"

RSpec.describe Metanorma::Iec::Docx::Adapter do
  include DocxHelper

  let(:pres_output) do
    Metanorma::Iec::Presentation::XMLConvert
      .new(presxml_options)
      .convert("test", terms_xml, true)
  end

  def terms_xml
    <<~INPUT
          <iso-standard xmlns="http://riboseinc.com/isoxml">
          <sections>
          <terms id="_terms_and_definitions" obligation="normative"><title>Terms and definitions</title>

      <term id="paddy1"><preferred><expression><name>paddy</name></expression></preferred>
      <domain>rice</domain>
      <definition><verbal-definition><p id="_eb29b35e-123e-4d1c-b50b-2714d41e747f">rice retaining its husk after threshing</p></verbal-definition></definition>
      <termexample id="_bd57bbf1-f948-4bae-b0ce-73c00431f892">
        <p id="_65c9a509-9a89-4b54-a890-274126aeb55c">Foreign seeds, husks, bran, sand, dust.</p>
        <ul>
        <li>A</li>
        </ul>
      </termexample>
      <termexample id="_bd57bbf1-f948-4bae-b0ce-73c00431f894">
        <ul>
        <li>A</li>
        </ul>
      </termexample>

      <source status="modified">
        <origin bibitemid="ISO7301" type="inline" citeas="ISO 7301:2011"><locality type="clause"><referenceFrom>3.1</referenceFrom></locality>ISO 7301:2011, 3.1</origin>
          <modification>
          <p id="_e73a417d-ad39-417d-a4c8-20e4e2529489">The term "cargo rice" is shown as deprecated, and Note 1 to entry is not included here</p>
        </modification>
      </source></term>

      <term id="paddy">
      <preferred><expression><name>paddy</name></expression></preferred>
      <admitted><expression><name>paddy rice</name></expression></admitted>
      <admitted><expression><name>rough rice</name></expression></admitted>
      <deprecates><expression><name>cargo rice</name></expression></deprecates>
      <definition><verbal-definition><p id="_eb29b35e-123e-4d1c-b50b-2714d41e747f">rice retaining its husk after threshing</p></verbal-definition></definition>
      <termnote id="_671a1994-4783-40d0-bc81-987d06ffb74e">
        <p id="_19830f33-e46c-42cc-94ca-a5ef101132d5">The starch of waxy rice consists almost entirely of amylopectin. The kernels have a tendency to stick together after cooking.</p>
      </termnote>
      <termnote id="_671a1994-4783-40d0-bc81-987d06ffb74f">
      <ul><li>A</li></ul>
        <p id="_19830f33-e46c-42cc-94ca-a5ef101132d5">The starch of waxy rice consists almost entirely of amylopectin. The kernels have a tendency to stick together after cooking.</p>
      </termnote>
      <termexample id="_bd57bbf1-f948-4bae-b0ce-73c00431f893">
        <ul>
        <li>A</li>
        </ul>
      </termexample>
      <source status="identical">
        <origin bibitemid="ISO7301" type="inline" citeas="ISO 7301:2011"><locality type="clause"><referenceFrom>3.1</referenceFrom></locality>ISO 7301:2011, 3.1</origin>
      </source></term>
      </terms>
      </sections>
      </iso-standard>
    INPUT
  end

  def expected_xml
    <<~INPUT
         <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
         #{PREFACE}</preface>
        <sections>
            <terms id="_" obligation="normative" displayorder="8">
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
               <term id="paddy1">
                  <fmt-name id="_">
                     <span class="fmt-caption-label">
                        <semx element="autonum" source="_">1</semx>
                        <span class="fmt-autonum-delim">.</span>
                        <semx element="autonum" source="paddy1">1</semx>
                     </span>
                  </fmt-name>
                  <fmt-xref-label>
                     <semx element="autonum" source="_">1</semx>
                     <span class="fmt-autonum-delim">.</span>
                     <semx element="autonum" source="paddy1">1</semx>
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
                  <domain id="_">rice</domain>
                  <definition id="_">
                     <verbal-definition>
                        <p original-id="_">rice retaining its husk after threshing</p>
                     </verbal-definition>
                  </definition>
                  <fmt-definition id="_">
                     <semx element="definition" source="_">
                        <p id="_">
                           &lt;
                           <semx element="domain" source="_">rice</semx>
                           &gt; rice retaining its husk after threshing
                        </p>
                     </semx>
                  </fmt-definition>
                  <termexample id="_" autonum="1">
                     <fmt-name id="_">
                        <span class="fmt-caption-label">
                           <span class="fmt-element-name">EXAMPLE</span>
                           <semx element="autonum" source="_">1</semx>
                        </span>
                     </fmt-name>
                     <fmt-xref-label>
                        <span class="fmt-element-name">Example</span>
                        <semx element="autonum" source="_">1</semx>
                     </fmt-xref-label>
                     <fmt-xref-label container="paddy1">
                        <span class="fmt-xref-container">
                           <semx element="autonum" source="_">1</semx>
                           <span class="fmt-autonum-delim">.</span>
                           <semx element="autonum" source="paddy1">1</semx>
                        </span>
                        <span class="fmt-comma">,</span>
                        <span class="fmt-element-name">Example</span>
                        <semx element="autonum" source="_">1</semx>
                     </fmt-xref-label>
                     <p id="_">Foreign seeds, husks, bran, sand, dust.</p>
                     <ul>
                        <li id="_">
                           <fmt-name id="_">
                              <semx element="autonum" source="_">•</semx>
                           </fmt-name>
                           A
                        </li>
                     </ul>
                  </termexample>
                  <termexample id="_" autonum="2">
                     <fmt-name id="_">
                        <span class="fmt-caption-label">
                           <span class="fmt-element-name">EXAMPLE</span>
                           <semx element="autonum" source="_">2</semx>
                        </span>
                     </fmt-name>
                     <fmt-xref-label>
                        <span class="fmt-element-name">Example</span>
                        <semx element="autonum" source="_">2</semx>
                     </fmt-xref-label>
                     <fmt-xref-label container="paddy1">
                        <span class="fmt-xref-container">
                           <semx element="autonum" source="_">1</semx>
                           <span class="fmt-autonum-delim">.</span>
                           <semx element="autonum" source="paddy1">1</semx>
                        </span>
                        <span class="fmt-comma">,</span>
                        <span class="fmt-element-name">Example</span>
                        <semx element="autonum" source="_">2</semx>
                     </fmt-xref-label>
                     <ul>
                        <li id="_">
                           <fmt-name id="_">
                              <semx element="autonum" source="_">•</semx>
                           </fmt-name>
                           A
                        </li>
                     </ul>
                  </termexample>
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
                     [SOURCE:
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
                     ]
                  </fmt-termsource>
               </term>
               <term id="paddy">
                  <fmt-name id="_">
                     <span class="fmt-caption-label">
                        <semx element="autonum" source="_">1</semx>
                        <span class="fmt-autonum-delim">.</span>
                        <semx element="autonum" source="paddy">2</semx>
                     </span>
                  </fmt-name>
                  <fmt-xref-label>
                     <semx element="autonum" source="_">1</semx>
                     <span class="fmt-autonum-delim">.</span>
                     <semx element="autonum" source="paddy">2</semx>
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
                  <admitted id="_">
                     <expression>
                        <name id="_">paddy rice</name>
                     </expression>
                  </admitted>
                  <admitted id="_">
                     <expression>
                        <name id="_">rough rice</name>
                     </expression>
                  </admitted>
                  <fmt-admitted>
                     <p>
                        <semx element="admitted" source="_">
                           <semx element="expression/name" source="_">paddy rice</semx>
                        </semx>
                     </p>
                     <p>
                        <semx element="admitted" source="_">
                           <semx element="expression/name" source="_">rough rice</semx>
                        </semx>
                     </p>
                  </fmt-admitted>
                  <deprecates id="_">
                     <expression>
                        <name id="_">cargo rice</name>
                     </expression>
                  </deprecates>
                  <fmt-deprecates>
                     <p>
                        DEPRECATED:
                        <semx element="deprecates" source="_">
                           <semx element="expression/name" source="_">cargo rice</semx>
                        </semx>
                     </p>
                  </fmt-deprecates>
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
                  <termexample id="_" autonum="">
                     <fmt-name id="_">
                        <span class="fmt-caption-label">
                           <span class="fmt-element-name">EXAMPLE</span>
                        </span>
                     </fmt-name>
                     <fmt-xref-label>
                        <span class="fmt-element-name">Example</span>
                     </fmt-xref-label>
                     <fmt-xref-label container="paddy">
                        <span class="fmt-xref-container">
                           <semx element="autonum" source="_">1</semx>
                           <span class="fmt-autonum-delim">.</span>
                           <semx element="autonum" source="paddy">2</semx>
                        </span>
                        <span class="fmt-comma">,</span>
                        <span class="fmt-element-name">Example</span>
                     </fmt-xref-label>
                     <ul>
                        <li id="_">
                           <fmt-name id="_">
                              <semx element="autonum" source="_">•</semx>
                           </fmt-name>
                           A
                        </li>
                     </ul>
                  </termexample>
                  <termnote id="_" autonum="1">
                     <fmt-name id="_">
                        <span class="fmt-caption-label">Note 1 to entry</span>
                        <span class="fmt-label-delim">: </span>
                     </fmt-name>
                     <fmt-xref-label>
                        <span class="fmt-element-name">Note</span>
                        <semx element="autonum" source="_">1</semx>
                     </fmt-xref-label>
                     <fmt-xref-label container="paddy">
                        <span class="fmt-xref-container">
                           <semx element="autonum" source="_">1</semx>
                           <span class="fmt-autonum-delim">.</span>
                           <semx element="autonum" source="paddy">2</semx>
                        </span>
                        <span class="fmt-comma">,</span>
                        <span class="fmt-element-name">Note</span>
                        <semx element="autonum" source="_">1</semx>
                     </fmt-xref-label>
                     <p id="_">The starch of waxy rice consists almost entirely of amylopectin. The kernels have a tendency to stick together after cooking.</p>
                  </termnote>
                  <termnote id="_" autonum="2">
                     <fmt-name id="_">
                        <span class="fmt-caption-label">Note 2 to entry</span>
                        <span class="fmt-label-delim">: </span>
                     </fmt-name>
                     <fmt-xref-label>
                        <span class="fmt-element-name">Note</span>
                        <semx element="autonum" source="_">2</semx>
                     </fmt-xref-label>
                     <fmt-xref-label container="paddy">
                        <span class="fmt-xref-container">
                           <semx element="autonum" source="_">1</semx>
                           <span class="fmt-autonum-delim">.</span>
                           <semx element="autonum" source="paddy">2</semx>
                        </span>
                        <span class="fmt-comma">,</span>
                        <span class="fmt-element-name">Note</span>
                        <semx element="autonum" source="_">2</semx>
                     </fmt-xref-label>
                     <ul>
                        <li id="_">
                           <fmt-name id="_">
                              <semx element="autonum" source="_">•</semx>
                           </fmt-name>
                           A
                        </li>
                     </ul>
                     <p id="_">The starch of waxy rice consists almost entirely of amylopectin. The kernels have a tendency to stick together after cooking.</p>
                  </termnote>
                  <source status="identical" id="_">
                     <origin bibitemid="ISO7301" type="inline" citeas="ISO 7301:2011">
                        <locality type="clause">
                           <referenceFrom>3.1</referenceFrom>
                        </locality>
                        ISO 7301:2011, 3.1
                     </origin>
                  </source>
                  <fmt-termsource status="identical">
                     [SOURCE:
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
                     </semx>
                     ]
                  </fmt-termsource>
               </term>
            </terms>
         </sections>
      </iso-standard>
    INPUT
  end

  def check_term_names(doc)
    expect(docx_paragraphs(doc, "TermNum")).to eq(%w[1.1 1.2])
    expect(docx_paragraphs(doc, "Terms")).to eq(%w[paddy paddy])
    expect(docx_paragraphs(doc, "TermsAdmitted"))
      .to eq(["paddy rice", "rough rice", "DEPRECATED: cargo rice"])
  end

  def check_definitions(doc)
    definitions = [
      "<rice> rice retaining its husk after threshing",
      "rice retaining its husk after threshing",
    ]
    expect(docx_paragraphs(doc, "Definition")).to eq(definitions)
  end

  def check_examples_and_notes(doc)
    expect(docx_paragraphs(doc, "Example"))
      .to eq(["EXAMPLE 1", "EXAMPLE 2", "EXAMPLE"])
    expect(docx_paragraphs(doc, "Note").join)
      .to include("Note 1 to entry:", "Note 2 to entry:", "amylopectin")
    expect(docx_paragraphs(doc, "Source").first)
      .to include("ISO 7301:2011, 3.1", "modified", "cargo rice")
  end

  it "processes IsoXML terms", :aggregate_failures do
    expect(strip_guid(pres_output)).to be_xml_equivalent_to expected_xml
    doc = docx_part(pres_output)
    check_term_names(doc)
    check_definitions(doc)
    check_examples_and_notes(doc)
  end
end
