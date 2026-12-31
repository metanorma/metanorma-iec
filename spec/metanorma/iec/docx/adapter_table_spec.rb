require "spec_helper"
require "metanorma/iec/docx"
require_relative "../../../support/docx_helper"

RSpec.describe Metanorma::Iec::Docx::Adapter do
  include DocxHelper

  let(:pres_output) do
    Metanorma::Iec::Presentation::XMLConvert
      .new(presxml_options)
      .convert("test", table_xml, true)
  end

  let(:doc) { docx_part(pres_output) }

  def table_xml
    <<~INPUT
            <iso-standard xmlns="http://riboseinc.com/isoxml">
            <preface>
            <foreword id="fwd">
              <table id="tableD-1" alt="tool tip" summary="long desc" width="70%" keep-with-next="true" keep-lines-together="true">
          <name>Repeatability and reproducibility of <em>husked</em> rice yield<fn reference="1"><p>X</p></fn></name>
          <colgroup>
          <col width="30%"/>
          <col width="20%"/>
          <col width="20%"/>
          <col width="20%"/>
          <col width="10%"/>
          </colgroup>
          <thead>
            <tr style="background-color: red;">
              <td rowspan="2" align="left">Description</td>
              <td colspan="4" align="center">Rice sample</td>
            </tr>
            <tr>
              <td valign="top" align="left" style="background-color: green;">Arborio</td>
              <td valign="middle" align="center">Drago<fn reference="a">
          <p id="_0fe65e9a-5531-408e-8295-eeff35f41a55">Parboiled rice.</p>
        </fn></td>
              <td valign="bottom" align="center">Balilla<fn reference="a">
          <p id="_0fe65e9a-5531-408e-8295-eeff35f41a55">Parboiled rice.</p>
        </fn></td>
              <td align="center">Thaibonnet</td>
            </tr>
            </thead>
            <tbody>
            <tr>
              <th align="left">Number of laboratories retained after eliminating outliers</th>
              <td align="center">13</td>
              <td align="center">11</td>
              <td align="center">13</td>
              <td align="center">13</td>
            </tr>
            <tr>
              <td align="left">Mean value, g/100 g</td>
              <td align="center">81,2</td>
              <td align="center">82,0</td>
              <td align="center">81,8</td>
              <td align="center">77,7</td>
            </tr>
            </tbody>
            <tfoot>
            <tr>
              <td align="left">Reproducibility limit, <stem type="AsciiMath">R</stem> (= 2,83 <stem type="AsciiMath">s_R</stem>)</td>
              <td align="center">2,89</td>
              <td align="center">0,57</td>
              <td align="center">2,26</td>
              <td align="center"><dl><dt>6,06</dt><dd>Definition</dd></dl></td>
            </tr>
          </tfoot>
          <key>
             <name>Key</name>
          <dl>
          <dt>Drago</dt>
        <dd>A type of rice</dd>
        </dl>
        </key>
              <source status="generalisation">
          <origin bibitemid="ISO712" type="inline" citeas="">
            <localityStack>
              <locality type="section">
                <referenceFrom>1</referenceFrom>
              </locality>
            </localityStack>
          </origin>
          <modification>
            <p id="_">with adjustments</p>
          </modification>
        </source>
              <source status="specialisation">
          <origin bibitemid="ISO712" type="inline" citeas="">
            <localityStack>
              <locality type="section">
                <referenceFrom>2</referenceFrom>
              </locality>
            </localityStack>
          </origin>
        </source>
        <note><p>This is a table about rice</p></note>
        </table>
        <table id="tableD-2" unnumbered="true">
        <tbody><tr><td>A</td></tr></tbody>
        </table>
        </foreword>
        </preface>
        <annex id="Annex1">
        <table id="AnnexTable">
        <tbody><tr><td>A</td></td></tbody>
        </table>
        <table>
        <tbody><tr><td>B</td></td></tbody>
        </table>
        </annex>
        <bibliography><references id="_normative_references" obligation="informative" normative="true"><title>Normative References</title>
        <bibitem id="ISO712" type="standard">
          <title format="text/plain">Cereals or cereal products</title>
          <title type="main" format="text/plain">Cereals and cereal products</title>
          <docidentifier type="ISO">ISO 712</docidentifier>
          <contributor>
            <role type="publisher"/>
            <organization>
              <name>International Organization for Standardization</name>
            </organization>
          </contributor>
        </bibitem>
      </bibliography>
        </iso-standard>
    INPUT
  end

  def expected_presentation_xml
    <<~OUTPUT
      <?xml version="1.0"?>
      <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
            <preface><clause type="toc" id="_" displayorder="1"><fmt-title depth="1" id="_">Contents</fmt-title></clause><pagebreak displayorder="2"/><p class="zzSTDTitle1" displayorder="3">INTERNATIONAL ELECTROTECHNICAL COMMISSION</p>
      <p class="zzSTDTitle1" displayorder="4">____________</p><p class="zzSTDTitle1" displayorder="5">&#xA0;</p>
      <p class="zzSTDTitle1" displayorder="6"><strong/></p>

      <p class="zzSTDTitle1" displayorder="7">&#xA0;</p>


            <foreword id="fwd" displayorder="8"><title id="_">FOREWORD</title><fmt-title depth="1" id="_"><semx element="title" source="_">FOREWORD</semx></fmt-title>
              <table id="tableD-1" alt="tool tip" summary="long desc" width="70%" keep-with-next="true" keep-lines-together="true" autonum="1">
          <name id="_">Repeatability and reproducibility of <em>husked</em> rice yield<fn original-id="_" original-reference="1"><p>X</p></fn></name><fmt-name id="_"><span class="fmt-caption-label"><span class="fmt-element-name">Table</span> <semx element="autonum" source="tableD-1">1</semx></span><span class="fmt-caption-delim">&#xA0;&#x2014; </span><semx element="name" source="_">Repeatability and reproducibility of <em>husked</em> rice yield<fn reference="1" id="_" original-reference="1" target="_"><p>X</p><fmt-fn-label><span class="fmt-caption-label"><sup><semx element="autonum" source="_">1</semx><span class="fmt-label-delim">)</span></sup></span></fmt-fn-label></fn></semx></fmt-name><fmt-xref-label><span class="fmt-element-name">Table</span> <semx element="autonum" source="tableD-1">1</semx></fmt-xref-label>
          <colgroup>
          <col width="30%"/>
          <col width="20%"/>
          <col width="20%"/>
          <col width="20%"/>
          <col width="10%"/>
          </colgroup>
          <thead>
            <tr style="background-color: red;">
              <td rowspan="2" align="left">Description</td>
              <td colspan="4" align="center">Rice sample</td>
            </tr>
            <tr>
              <td valign="top" align="left" style="background-color: green;">Arborio</td>
              <td valign="middle" align="center">Drago<fn reference="a" id="_" target="_">
          <p original-id="_">Parboiled rice.</p>
        <fmt-fn-label><span class="fmt-caption-label"><sup><semx element="autonum" source="_">a</semx></sup></span></fmt-fn-label></fn></td>
              <td valign="bottom" align="center">Balilla<fn reference="a" id="_" target="_">
          <p id="_">Parboiled rice.</p>
        <fmt-fn-label><span class="fmt-caption-label"><sup><semx element="autonum" source="_">a</semx></sup></span></fmt-fn-label></fn></td>
              <td align="center">Thaibonnet</td>
            </tr>
            </thead>
            <tbody>
            <tr>
              <th align="left">Number of laboratories retained after eliminating outliers</th>
              <td align="center">13</td>
              <td align="center">11</td>
              <td align="center">13</td>
              <td align="center">13</td>
            </tr>
            <tr>
              <td align="left">Mean value, g/100 g</td>
              <td align="center">81,2</td>
              <td align="center">82,0</td>
              <td align="center">81,8</td>
              <td align="center">77,7</td>
            </tr>
            </tbody>
            <tfoot>
            <tr>
              <td align="left">Reproducibility limit, <stem type="AsciiMath" id="_">R</stem><fmt-stem type="AsciiMath"><semx element="stem" source="_">R</semx></fmt-stem> (= 2,83 <stem type="AsciiMath" id="_">s_R</stem><fmt-stem type="AsciiMath"><semx element="stem" source="_">s_R</semx></fmt-stem>)</td>
              <td align="center">2,89</td>
              <td align="center">0,57</td>
              <td align="center">2,26</td>
              <td align="center"><dl><dt>6,06</dt><dd>Definition</dd></dl></td>
            </tr>
          </tfoot>
          <key>
             <name>Key</name>
          <dl>
          <dt>Drago</dt>
        <dd>A type of rice</dd>
        </dl>
        </key>
              <source status="generalisation" id="_">
          <origin bibitemid="ISO712" type="inline" citeas="">
            <localityStack>
              <locality type="section">
                <referenceFrom>1</referenceFrom>
              </locality>
            </localityStack>
          </origin>
          <modification id="_">
            <p id="_">with adjustments</p>
          </modification>
        </source><fmt-source>[SOURCE: <semx element="source" source="_"><origin bibitemid="ISO712" type="inline" citeas="" id="_"><localityStack><locality type="section"><referenceFrom>1</referenceFrom></locality></localityStack></origin><semx element="origin" source="_"><fmt-xref type="inline" target="ISO712">ISO&#xA0;712,  Section 1</fmt-xref></semx> &#x2014; <semx element="modification" source="_">with adjustments</semx></semx>; <semx element="source" source="_">
          <origin bibitemid="ISO712" type="inline" citeas="" id="_">
            <localityStack>
              <locality type="section">
                <referenceFrom>2</referenceFrom>
              </locality>
            </localityStack>
          </origin><semx element="origin" source="_"><fmt-xref type="inline" target="ISO712">ISO&#xA0;712,  Section 2</fmt-xref></semx>
        </semx>]</fmt-source>
              <source status="specialisation" id="_">
          <origin bibitemid="ISO712" type="inline" citeas="">
            <localityStack>
              <locality type="section">
                <referenceFrom>2</referenceFrom>
              </locality>
            </localityStack>
          </origin>
        </source>
        <note><fmt-name id="_"><span class="fmt-caption-label"><span class="fmt-element-name">NOTE</span></span><span class="fmt-label-delim"><tab/></span></fmt-name><p>This is a table about rice</p></note>
        <fmt-footnote-container><fmt-fn-body id="_" target="_" reference="a"><semx element="fn" source="_">
          <p id="_"><fmt-fn-label><span class="fmt-caption-label"><sup><semx element="autonum" source="_">a</semx></sup></span><span class="fmt-caption-delim"><tab/></span></fmt-fn-label>Parboiled rice.</p>
        </semx></fmt-fn-body></fmt-footnote-container></table>
        <table id="tableD-2" unnumbered="true">
        <tbody><tr><td>A</td></tr></tbody>
        </table>
        </foreword>
        </preface><sections><references id="_" obligation="informative" normative="true" displayorder="9"><title id="_">Normative References</title><fmt-title depth="1" id="_"><span class="fmt-caption-label"><semx element="autonum" source="_">1</semx></span><span class="fmt-caption-delim"><tab/></span><semx element="title" source="_">Normative References</semx></fmt-title><fmt-xref-label><span class="fmt-element-name">Clause</span> <semx element="autonum" source="_">1</semx></fmt-xref-label>
        <bibitem id="ISO712" type="standard"><biblio-tag>ISO&#xA0;712, </biblio-tag><formattedref><span class="stddocTitle">Cereals and cereal products</span></formattedref>
          <title format="text/plain">Cereals or cereal products</title>
          <title type="main" format="text/plain">Cereals and cereal products</title>
          <docidentifier type="ISO">ISO&#xA0;712</docidentifier><docidentifier scope="biblio-tag">ISO&#xA0;712</docidentifier>
          <contributor>
            <role type="publisher"/>
            <organization>
              <name>International Organization for Standardization</name>
            </organization>
          </contributor>
        </bibitem>
      </references></sections>
        <annex id="Annex1" autonum="A" displayorder="10"><variant-title type="toc"><span class="fmt-caption-label"><span class="fmt-element-name">Annex</span> <semx element="autonum" source="Annex1">A</semx></span></variant-title><fmt-title id="_"><strong><span class="fmt-caption-label"><span class="fmt-element-name">Annex</span> <semx element="autonum" source="Annex1">A</semx></span></strong><br/><span class="fmt-obligation">(informative)</span></fmt-title><fmt-xref-label><span class="fmt-element-name">Annex</span> <semx element="autonum" source="Annex1">A</semx></fmt-xref-label>
        <table id="AnnexTable" autonum="A.1"><fmt-name id="_"><span class="fmt-caption-label"><span class="fmt-element-name">Table</span> <semx element="autonum" source="Annex1">A</semx><span class="fmt-autonum-delim">.</span><semx element="autonum" source="AnnexTable">1</semx></span></fmt-name><fmt-xref-label><span class="fmt-element-name">Table</span> <semx element="autonum" source="Annex1">A</semx><span class="fmt-autonum-delim">.</span><semx element="autonum" source="AnnexTable">1</semx></fmt-xref-label>
        <tbody><tr><td>A</td></tr></tbody>
        </table>
        <table><fmt-name id="_"><span class="fmt-caption-label"><span class="fmt-element-name">Table</span></span></fmt-name>
        <tbody><tr><td>B</td></tr></tbody>
        </table>
        </annex>
        <bibliography>
        </bibliography>
      <fmt-footnote-container><fmt-fn-body id="_" target="_" reference="1"><semx element="fn" source="_"><p><fmt-fn-label><span class="fmt-caption-label"><sup><semx element="autonum" source="_">1</semx></sup></span><span class="fmt-caption-delim"><tab/></span></fmt-fn-label>X</p></semx></fmt-fn-body></fmt-footnote-container></iso-standard>
    OUTPUT
  end

  def check_table_heading(doc)
    expect(docx_paragraphs(doc, "Tabletitle").first)
      .to include("Repeatability and reproducibility of husked rice yield")
    expect(docx_paragraphs(doc, "Tableheader"))
      .to eq(["Description", "Rice sample", "Arborio", "Dragoa",
              "Balillaa", "Thaibonnet"])
    expect(doc.at_xpath("//w:gridSpan/@w:val").text).to eq("4")
  end

  def check_table_rows(doc)
    expect(docx_paragraphs(doc, "Tablebody"))
      .to include("Mean value, g/100 g", "81,2", "82,0", "81,8", "77,7")
    expect(docx_paragraphs(doc, "Tablefooter"))
      .to include("2,89", "0,57", "2,26", "6,06", "Definition")
    expect(docx_paragraphs(doc, "Tablefootnote"))
      .to eq(["1 X", "a Parboiled rice."])
  end

  def check_table_notes_and_examples(doc)
    expect(docx_paragraphs(doc, "Note"))
      .to eq(["NOTEThis is a table about rice"])
    expect(docx_paragraphs(doc, "Definition"))
      .to eq(["Drago", "A type of rice"])
    expect(docx_paragraphs(doc, "Tablebody").last(3)).to eq(%w[A A B])
  end

  it "processes IsoXML tables", :aggregate_failures do
    expect(strip_guid(pres_output))
      .to be_xml_equivalent_to expected_presentation_xml
    check_table_heading(doc)
    check_table_rows(doc)
    check_table_notes_and_examples(doc)
  end
end
