require "spec_helper"
require_relative "../support/docx_helper"

RSpec.describe IsoDoc do
  include DocxHelper

  it "draws the IEC title block on the foreword page and before the clauses",
     :aggregate_failures do
    doc = docx_part(<<~INPUT)
      <metanorma xmlns="https://www.metanorma.org/ns/standoc">
      <bibdata/>
      <preface>
        <p class="zzSTDTitle1" displayorder="1">INTERNATIONAL ELECTROTECHNICAL COMMISSION</p>
        <p class="zzSTDTitle1" displayorder="2"><strong>Cereals</strong></p>
        <foreword id="F" displayorder="3"><fmt-title>FOREWORD</fmt-title><p id="A">Text</p></foreword>
      </preface>
      <sections>
        <p class="zzSTDTitle1" displayorder="4"><strong>Cereals</strong></p>
        <clause id="D" type="scope" displayorder="5"><fmt-title>Scope</fmt-title><p id="E">Text</p></clause>
      </sections>
      </metanorma>
    INPUT
    titles = doc.xpath("//w:p[w:pPr/w:pStyle/@w:val='MainTitle1']")
    expect(titles.map(&:text))
      .to eq(["INTERNATIONAL ELECTROTECHNICAL COMMISSION", "Cereals", "Cereals"])
    expect(titles.xpath("./w:pPr/w:jc/@w:val").map(&:value).uniq).to eq(["center"])
    expect(titles.xpath(".//w:rPr[not(w:caps)]|.//w:color")).to be_empty
    heading = titles[1].at_xpath("./following-sibling::w:p[1]")
    expect(heading.text).to eq("FOREWORD")
    expect(heading.at_xpath("./w:pPr/w:pageBreakBefore/@w:val")&.value).to eq("false")
  end

  it "processes section names", :aggregate_failures do
    input = <<~INPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml">
      <preface>
      <foreword obligation="informative">
         <title>Foreword</title>
         <p id="A">This is a preamble</p>
       </foreword>
        <introduction id="B" obligation="informative"><title>Introduction</title><clause id="C" inline-header="false" obligation="informative">
         <title>Introduction Subsection</title>
       </clause>
       <p>This is patent boilerplate</p>
       </introduction></preface><sections>
       <clause id="D" obligation="normative" type="scope">
         <title>Scope</title>
         <p id="E">Text</p>
       </clause>

       <clause id="H" obligation="normative"><title>Terms, definitions, symbols and abbreviated terms</title><terms id="I" obligation="normative">
         <title>Normal Terms</title>
         <term id="J">
         <preferred><expression><name>Term2</name></expression></preferred>
       </term>
       </terms>
       <definitions id="K">
         <dl>
         <dt>Symbol</dt>
         <dd>Definition</dd>
         </dl>
       </definitions>
       </clause>
       <definitions id="L">
         <dl>
         <dt>Symbol</dt>
         <dd>Definition</dd>
         </dl>
       </definitions>
       <clause id="M" inline-header="false" obligation="normative"><title>Clause 4</title><clause id="N" inline-header="false" obligation="normative">
         <title>Introduction</title>
       </clause>
       <clause id="O" inline-header="false" obligation="normative">
         <title>Clause 4.2</title>
       </clause></clause>

       </sections><annex id="P" inline-header="false" obligation="normative">
         <title>Annex</title>
         <clause id="Q" inline-header="false" obligation="normative">
         <title>Annex A.1</title>
         <clause id="Q1" inline-header="false" obligation="normative">
         <title>Annex A.1a</title>
         </clause>
       </clause>
              <appendix id="Q2" inline-header="false" obligation="normative">
         <title>An Appendix</title>
       </appendix>
       </annex><bibliography><references id="R" obligation="informative" normative="true">
         <title>Normative References</title>
       </references><clause id="S" obligation="informative">
         <title>Bibliography</title>
         <references id="T" obligation="informative" normative="false">
         <title>Bibliography Subsection</title>
       </references>
       </clause>
       </bibliography>
       </iso-standard>
    INPUT

    presxml = <<~OUTPUT
       <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
       #{PREFACE}
               <foreword obligation="informative" displayorder="8" id="_">
                  <title id="_">Foreword</title>
                  <fmt-title id="_" depth="1">
                     <semx element="title" source="_">Foreword</semx>
                  </fmt-title>
                  <p id="A">This is a preamble</p>
               </foreword>
               <introduction id="B" obligation="informative" displayorder="9">
                  <title id="_">Introduction</title>
                  <fmt-title id="_" depth="1">
                     <semx element="title" source="_">Introduction</semx>
                  </fmt-title>
                  <clause id="C" inline-header="false" obligation="informative">
                     <title id="_">Introduction Subsection</title>
                     <fmt-title id="_" depth="2">
                        <span class="fmt-caption-label">
                           <semx element="autonum" source="B">0</semx>
                           <span class="fmt-autonum-delim">.</span>
                           <semx element="autonum" source="C">1</semx>
                        </span>
                        <span class="fmt-caption-delim">
                           <tab/>
                        </span>
                        <semx element="title" source="_">Introduction Subsection</semx>
                     </fmt-title>
                     <fmt-xref-label>
                        <semx element="autonum" source="B">0</semx>
                        <span class="fmt-autonum-delim">.</span>
                        <semx element="autonum" source="C">1</semx>
                     </fmt-xref-label>
                  </clause>
                  <p>This is patent boilerplate</p>
               </introduction>
            </preface>
          <sections>
              <clause id="D" obligation="normative" type="scope" displayorder="10">
                 <title id="_">Scope</title>
                 <fmt-title depth="1" id="_">
                    <span class="fmt-caption-label">
                       <semx element="autonum" source="D">1</semx>
                    </span>
                    <span class="fmt-caption-delim">
                       <tab/>
                    </span>
                    <semx element="title" source="_">Scope</semx>
                 </fmt-title>
                 <fmt-xref-label>
                    <span class="fmt-element-name">Clause</span>
                    <semx element="autonum" source="D">1</semx>
                 </fmt-xref-label>
                 <p id="E">Text</p>
              </clause>
              <clause id="H" obligation="normative" displayorder="12">
                 <title id="_">Terms, definitions, symbols and abbreviated terms</title>
                 <fmt-title depth="1" id="_">
                    <span class="fmt-caption-label">
                       <semx element="autonum" source="H">3</semx>
                    </span>
                    <span class="fmt-caption-delim">
                       <tab/>
                    </span>
                    <semx element="title" source="_">Terms, definitions, symbols and abbreviated terms</semx>
                 </fmt-title>
                 <fmt-xref-label>
                    <span class="fmt-element-name">Clause</span>
                    <semx element="autonum" source="H">3</semx>
                 </fmt-xref-label>
                 <terms id="I" obligation="normative">
                    <title id="_">Normal Terms</title>
                    <fmt-title depth="2" id="_">
                       <span class="fmt-caption-label">
                          <semx element="autonum" source="H">3</semx>
                          <span class="fmt-autonum-delim">.</span>
                          <semx element="autonum" source="I">1</semx>
                       </span>
                       <span class="fmt-caption-delim">
                          <tab/>
                       </span>
                       <semx element="title" source="_">Normal Terms</semx>
                    </fmt-title>
                    <fmt-xref-label>
                       <semx element="autonum" source="H">3</semx>
                       <span class="fmt-autonum-delim">.</span>
                       <semx element="autonum" source="I">1</semx>
                    </fmt-xref-label>
                    <term id="J">
                       <fmt-name id="_">
                          <span class="fmt-caption-label">
                             <semx element="autonum" source="H">3</semx>
                             <span class="fmt-autonum-delim">.</span>
                             <semx element="autonum" source="I">1</semx>
                             <span class="fmt-autonum-delim">.</span>
                             <semx element="autonum" source="J">1</semx>
                          </span>
                       </fmt-name>
                       <fmt-xref-label>
                          <semx element="autonum" source="H">3</semx>
                          <span class="fmt-autonum-delim">.</span>
                          <semx element="autonum" source="I">1</semx>
                          <span class="fmt-autonum-delim">.</span>
                          <semx element="autonum" source="J">1</semx>
                       </fmt-xref-label>
                       <preferred id="_">
                          <expression>
                             <name id="_">Term2</name>
                          </expression>
                       </preferred>
                       <fmt-preferred>
                          <p>
                             <semx element="preferred" source="_">
                                <strong>
                                   <semx element="expression/name" source="_">Term2</semx>
                                </strong>
                             </semx>
                          </p>
                       </fmt-preferred>
                    </term>
                 </terms>
                 <definitions id="K">
                    <title id="_">Symbols</title>
                    <fmt-title depth="2" id="_">
                       <span class="fmt-caption-label">
                          <semx element="autonum" source="H">3</semx>
                          <span class="fmt-autonum-delim">.</span>
                          <semx element="autonum" source="K">2</semx>
                       </span>
                       <span class="fmt-caption-delim">
                          <tab/>
                       </span>
                       <semx element="title" source="_">Symbols</semx>
                    </fmt-title>
                    <fmt-xref-label>
                       <semx element="autonum" source="H">3</semx>
                       <span class="fmt-autonum-delim">.</span>
                       <semx element="autonum" source="K">2</semx>
                    </fmt-xref-label>
                    <dl>
                       <dt>Symbol</dt>
                       <dd>Definition</dd>
                    </dl>
                 </definitions>
              </clause>
              <definitions id="L" displayorder="13">
                 <title id="_">Symbols</title>
                 <fmt-title depth="1" id="_">
                    <span class="fmt-caption-label">
                       <semx element="autonum" source="L">4</semx>
                    </span>
                    <span class="fmt-caption-delim">
                       <tab/>
                    </span>
                    <semx element="title" source="_">Symbols</semx>
                 </fmt-title>
                 <fmt-xref-label>
                    <span class="fmt-element-name">Clause</span>
                    <semx element="autonum" source="L">4</semx>
                 </fmt-xref-label>
                 <dl>
                    <dt>Symbol</dt>
                    <dd>Definition</dd>
                 </dl>
              </definitions>
              <clause id="M" inline-header="false" obligation="normative" displayorder="14">
                 <title id="_">Clause 4</title>
                 <fmt-title depth="1" id="_">
                    <span class="fmt-caption-label">
                       <semx element="autonum" source="M">5</semx>
                    </span>
                    <span class="fmt-caption-delim">
                       <tab/>
                    </span>
                    <semx element="title" source="_">Clause 4</semx>
                 </fmt-title>
                 <fmt-xref-label>
                    <span class="fmt-element-name">Clause</span>
                    <semx element="autonum" source="M">5</semx>
                 </fmt-xref-label>
                 <clause id="N" inline-header="false" obligation="normative">
                    <title id="_">Introduction</title>
                    <fmt-title depth="2" id="_">
                       <span class="fmt-caption-label">
                          <semx element="autonum" source="M">5</semx>
                          <span class="fmt-autonum-delim">.</span>
                          <semx element="autonum" source="N">1</semx>
                       </span>
                       <span class="fmt-caption-delim">
                          <tab/>
                       </span>
                       <semx element="title" source="_">Introduction</semx>
                    </fmt-title>
                    <fmt-xref-label>
                       <semx element="autonum" source="M">5</semx>
                       <span class="fmt-autonum-delim">.</span>
                       <semx element="autonum" source="N">1</semx>
                    </fmt-xref-label>
                 </clause>
                 <clause id="O" inline-header="false" obligation="normative">
                    <title id="_">Clause 4.2</title>
                    <fmt-title depth="2" id="_">
                       <span class="fmt-caption-label">
                          <semx element="autonum" source="M">5</semx>
                          <span class="fmt-autonum-delim">.</span>
                          <semx element="autonum" source="O">2</semx>
                       </span>
                       <span class="fmt-caption-delim">
                          <tab/>
                       </span>
                       <semx element="title" source="_">Clause 4.2</semx>
                    </fmt-title>
                    <fmt-xref-label>
                       <semx element="autonum" source="M">5</semx>
                       <span class="fmt-autonum-delim">.</span>
                       <semx element="autonum" source="O">2</semx>
                    </fmt-xref-label>
                 </clause>
              </clause>
              <references id="R" obligation="informative" normative="true" displayorder="11">
                 <title id="_">Normative References</title>
                 <fmt-title depth="1" id="_">
                    <span class="fmt-caption-label">
                       <semx element="autonum" source="R">2</semx>
                    </span>
                    <span class="fmt-caption-delim">
                       <tab/>
                    </span>
                    <semx element="title" source="_">Normative References</semx>
                 </fmt-title>
                 <fmt-xref-label>
                    <span class="fmt-element-name">Clause</span>
                    <semx element="autonum" source="R">2</semx>
                 </fmt-xref-label>
              </references>
           </sections>
           <annex id="P" inline-header="false" obligation="normative" autonum="A" displayorder="15">
              <title id="_">Annex</title>
              <fmt-title id="_">
                 <strong>
                    <span class="fmt-caption-label">
                       <span class="fmt-element-name">Annex</span>
                       <semx element="autonum" source="P">A</semx>
                    </span>
                 </strong>
                 <br/>
                 <span class="fmt-obligation">(normative)</span>
                 <span class="fmt-caption-delim">
                    <br/>
                    <br/>
                 </span>
                 <semx element="title" source="_">
                    <strong>Annex</strong>
                 </semx>
              </fmt-title>
              <fmt-xref-label>
                 <span class="fmt-element-name">Annex</span>
                 <semx element="autonum" source="P">A</semx>
              </fmt-xref-label>
      <variant-title type="toc">
         <span class="fmt-caption-label">
            <span class="fmt-element-name">Annex</span>
            <semx element="autonum" source="P">A</semx>
         </span>
         <br/>
         <span class="fmt-obligation">(normative)</span>
         <span class="fmt-caption-delim">
            <tab/>
         </span>
         <semx element="title" source="_">Annex</semx>
      </variant-title>
              <clause id="Q" inline-header="false" obligation="normative">
                 <title id="_">Annex A.1</title>
                 <fmt-title depth="2" id="_">
                    <span class="fmt-caption-label">
                       <semx element="autonum" source="P">A</semx>
                       <span class="fmt-autonum-delim">.</span>
                       <semx element="autonum" source="Q">1</semx>
                    </span>
                    <span class="fmt-caption-delim">
                       <tab/>
                    </span>
                    <semx element="title" source="_">Annex A.1</semx>
                 </fmt-title>
                 <fmt-xref-label>
                    <span class="fmt-element-name">Clause</span>
                    <semx element="autonum" source="P">A</semx>
                    <span class="fmt-autonum-delim">.</span>
                    <semx element="autonum" source="Q">1</semx>
                 </fmt-xref-label>
                 <clause id="Q1" inline-header="false" obligation="normative">
                    <title id="_">Annex A.1a</title>
                    <fmt-title depth="3" id="_">
                       <span class="fmt-caption-label">
                          <semx element="autonum" source="P">A</semx>
                          <span class="fmt-autonum-delim">.</span>
                          <semx element="autonum" source="Q">1</semx>
                          <span class="fmt-autonum-delim">.</span>
                          <semx element="autonum" source="Q1">1</semx>
                       </span>
                       <span class="fmt-caption-delim">
                          <tab/>
                       </span>
                       <semx element="title" source="_">Annex A.1a</semx>
                    </fmt-title>
                    <fmt-xref-label>
                       <semx element="autonum" source="P">A</semx>
                       <span class="fmt-autonum-delim">.</span>
                       <semx element="autonum" source="Q">1</semx>
                       <span class="fmt-autonum-delim">.</span>
                       <semx element="autonum" source="Q1">1</semx>
                    </fmt-xref-label>
                 </clause>
              </clause>
              <appendix id="Q2" inline-header="false" obligation="normative" autonum="1">
                 <title id="_">An Appendix</title>
                 <fmt-title depth="2" id="_">
                    <span class="fmt-caption-label">
                       <span class="fmt-element-name">Appendix</span>
                       <semx element="autonum" source="Q2">1</semx>
                    </span>
                    <span class="fmt-caption-delim">
                       <tab/>
                    </span>
                    <semx element="title" source="_">An Appendix</semx>
                 </fmt-title>
                 <fmt-xref-label>
                    <span class="fmt-element-name">Appendix</span>
                    <semx element="autonum" source="Q2">1</semx>
                 </fmt-xref-label>
                 <fmt-xref-label container="P">
                    <span class="fmt-xref-container">
                       <span class="fmt-element-name">Annex</span>
                       <semx element="autonum" source="P">A</semx>
                    </span>
                    <span class="fmt-comma">,</span>
                    <span class="fmt-element-name">Appendix</span>
                    <semx element="autonum" source="Q2">1</semx>
                 </fmt-xref-label>
              </appendix>
           </annex>
           <bibliography>
              <clause id="S" obligation="informative" displayorder="16">
                 <title id="_">Bibliography</title>
                 <fmt-title depth="1" id="_">
                    <semx element="title" source="_">Bibliography</semx>
                 </fmt-title>
                 <references id="T" obligation="informative" normative="false">
                    <title id="_">Bibliography Subsection</title>
                    <fmt-title depth="2" id="_">
                       <semx element="title" source="_">Bibliography Subsection</semx>
                    </fmt-title>
                 </references>
              </clause>
           </bibliography>
        </iso-standard>
    OUTPUT

    pres_output = IsoDoc::Iec::PresentationXMLConvert.new(presxml_options)
      .convert("test", input, true)
    expect(strip_guid(pres_output))
      .to be_xml_equivalent_to presxml
    doc = docx_part(pres_output)
    expect(docx_paragraphs(doc, "ForewordTitle")).to eq(["Foreword"])
    expect(docx_paragraphs(doc, "IntroTitle")).to eq(["Introduction"])
    headings = [
      "Scope",
      "Normative References",
      "Terms, definitions, symbols and abbreviated terms",
      "Symbols",
      "Clause 4",
      "Bibliography",
    ]
    subheadings = [
      "Normal Terms",
      "Symbols",
      "Introduction",
      "Clause 4.2",
      "Bibliography Subsection",
    ]
    expect(docx_paragraphs(doc, "Heading1")).to eq(headings)
    expect(docx_paragraphs(doc, "Heading2")).to eq(subheadings)
    expect(docx_paragraphs(doc, "ANNEX")).to eq(["(normative)Annex"])
    expect(docx_paragraphs(doc, "a2"))
      .to eq(["0.1Introduction Subsection", "Annex A.1", "An Appendix"])
    expect(docx_paragraphs(doc, "a3")).to eq(["Annex A.1a"])
  end

  it "processes subclauses with and without titles" do
    input = <<~INPUT
            <iso-standard xmlns="http://riboseinc.com/isoxml">
             <sections>
             <clause id="D" obligation="normative">
               <title>Scope</title>
      <clause id="D1" obligation="normative">
               <title>Scope 1</title>
               </clause>
      <clause id="D2" obligation="normative">
               </clause>
             </clause>
             </sections>
             </iso-standard>
    INPUT
    output = <<~OUTPUT
      <iso-standard xmlns='http://riboseinc.com/isoxml' type="presentation">
      #{PREFACE}</preface>
          <sections>
              <clause id="D" obligation="normative" displayorder="8">
                 <title id="_">Scope</title>
                 <fmt-title id="_" depth="1">
                    <span class="fmt-caption-label">
                       <semx element="autonum" source="D">1</semx>
                    </span>
                    <span class="fmt-caption-delim">
                       <tab/>
                    </span>
                    <semx element="title" source="_">Scope</semx>
                 </fmt-title>
                 <fmt-xref-label>
                    <span class="fmt-element-name">Clause</span>
                    <semx element="autonum" source="D">1</semx>
                 </fmt-xref-label>
                 <clause id="D1" obligation="normative">
                    <title id="_">Scope 1</title>
                    <fmt-title id="_" depth="2">
                       <span class="fmt-caption-label">
                          <semx element="autonum" source="D">1</semx>
                          <span class="fmt-autonum-delim">.</span>
                          <semx element="autonum" source="D1">1</semx>
                       </span>
                       <span class="fmt-caption-delim">
                          <tab/>
                       </span>
                       <semx element="title" source="_">Scope 1</semx>
                    </fmt-title>
                    <fmt-xref-label>
                       <semx element="autonum" source="D">1</semx>
                       <span class="fmt-autonum-delim">.</span>
                       <semx element="autonum" source="D1">1</semx>
                    </fmt-xref-label>
                 </clause>
                 <clause id="D2" inline-header="true" obligation="normative">
                    <fmt-title id="_" depth="2">
                       <span class="fmt-caption-label">
                          <semx element="autonum" source="D">1</semx>
                          <span class="fmt-autonum-delim">.</span>
                          <semx element="autonum" source="D2">2</semx>
                       </span>
                    </fmt-title>
                    <fmt-xref-label>
                       <semx element="autonum" source="D">1</semx>
                       <span class="fmt-autonum-delim">.</span>
                       <semx element="autonum" source="D2">2</semx>
                    </fmt-xref-label>
                 </clause>
              </clause>
           </sections>
        </iso-standard>
    OUTPUT
    expect(strip_guid(IsoDoc::Iec::PresentationXMLConvert.new(presxml_options)
      .convert("test", input, true))).to be_xml_equivalent_to output
  end

  it "adds colophon to published standard (Word)", :aggregate_failures do
    input = <<~INPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml">
      <bibdata>
        <status>
          <stage abbreviation="PPUB">60</stage>
          <substage abbreviation="PPUB">60</substage>
        </status>
      </bibdata>
      <sections>
      </sections>
      <colophon><clause><p>Published by IEC</p></clause></colophon>
      </iso-standard>
    INPUT
    doc = docx_part(input)
    expect(docx_paragraphs(doc, "zzCover")).to include("IS stage")
    expect(doc.xpath("//w:t").last.text).to eq("Published by IEC")
  end

  it "omits the colophon from draft DOCX", :aggregate_failures do
    input = <<~INPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml">
      <bibdata>
        <status>
          <stage abbreviation="CD">30</stage>
          <substage abbreviation="CD">00</substage>
        </status>
      </bibdata>
      <sections>
      </sections>
      </iso-standard>
    INPUT
    doc = docx_part(input)
    expect(docx_paragraphs(doc, "zzCover")).to include("CD stage")
    expect(doc.xpath("//w:t").last.text).to eq("Contents")
  end

  it "adds boilerplate to foreword" do
    input = <<~INPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml">
      <bibdata>
        <ext><doctype>International Standard</doctype></ext>
      </bibdata>
      <boilerplate>
        <legal-statement>
          <p>Boilerplate</p>
        </legal-statement>
      </boilerplate>
      <sections>
      <clause/>
      </sections>
      </iso-standard>
    INPUT
    output = <<~OUTPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
        <bibdata>
          <ext>
            <doctype>International Standard</doctype>
          </ext>
        </bibdata>
        <boilerplate>
          <legal-statement>
            <p>Boilerplate</p>
          </legal-statement>
        </boilerplate>
        #{PREFACE}
            <foreword id="_" displayorder="8">
               <title id="_">FOREWORD</title>
               <fmt-title id="_" depth="1">
                  <semx element="title" source="_">FOREWORD</semx>
               </fmt-title>
               <clause type="boilerplate_legal" id="_">
                  <p>Boilerplate</p>
               </clause>
            </foreword>
         </preface>
         <sections>
            <clause id="_" displayorder="9">
               <fmt-title id="_" depth="1">
                  <span class="fmt-caption-label">
                     <semx element="autonum" source="_">1</semx>
                  </span>
               </fmt-title>
               <fmt-xref-label>
                  <span class="fmt-element-name">Clause</span>
                  <semx element="autonum" source="_">1</semx>
               </fmt-xref-label>
            </clause>
         </sections>
      </iso-standard>
    OUTPUT
    expect(strip_guid(IsoDoc::Iec::PresentationXMLConvert.new(presxml_options)
      .convert("test", input, true)
    .sub(%r{<localized-strings>.*</localized-strings>}m, "")))
      .to be_xml_equivalent_to output

    input = <<~INPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml">
      <bibdata>
        <ext><doctype>International Standard</doctype></ext>
      </bibdata>
      <boilerplate>
        <legal-statement>
          <p>Boilerplate</p>
        </legal-statement>
      </boilerplate>
      <preface><foreword><title>Foreword</title><p>A</p></foreword></preface>
      <sections/>
      </iso-standard>
    INPUT
    output = <<~OUTPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
        <bibdata>
          <ext>
            <doctype>International Standard</doctype>
          </ext>
        </bibdata>
        <boilerplate>
          <legal-statement>
            <p>Boilerplate</p>
          </legal-statement>
        </boilerplate>
        #{PREFACE}
                <foreword displayorder="8" id="_">
                         <title id="_">Foreword</title>
         <fmt-title id="_" depth="1">
            <semx element="title" source="_">Foreword</semx>
         </fmt-title>
                <clause type="boilerplate_legal" id="_">
        <p>Boilerplate</p>
      </clause>
          <p>A</p>
        </foreword>
        </preface>
        <sections/>
      </iso-standard>
    OUTPUT
    expect(strip_guid(IsoDoc::Iec::PresentationXMLConvert.new(presxml_options)
      .convert("test", input, true)
    .sub(%r{<localized-strings>.*</localized-strings>}m, "")))
      .to be_xml_equivalent_to output
  end

  it "does not add boilerplate to foreword in amendments" do
    input = <<~INPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml">
      <bibdata>
        <ext><doctype>Amendment</doctype></ext>
      </bibdata>
      <boilerplate>
        <legal-statement>
          <p>Boilerplate</p>
        </legal-statement>
      </boilerplate>
      <sections/>
      </iso-standard>
    INPUT
    output = <<~OUTPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
        <bibdata>
          <ext>
            <doctype>Amendment</doctype>
          </ext>
        </bibdata>
        <boilerplate>
          <legal-statement>
            <p>Boilerplate</p>
          </legal-statement>
        </boilerplate>
        #{PREFACE}
        </preface>
        <sections/>
      </iso-standard>
    OUTPUT
    expect(strip_guid(IsoDoc::Iec::PresentationXMLConvert.new(presxml_options)
      .convert("test", input, true)
    .sub(%r{<localized-strings>.*</localized-strings>}m, "")))
      .to be_xml_equivalent_to output

    input = <<~INPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml">
      <bibdata>
        <ext><doctype>Amendment</doctype></ext>
      </bibdata>
      <boilerplate>
        <legal-statement>
          <p>Boilerplate</p>
        </legal-statement>
      </boilerplate>
      <preface><foreword><title>Foreword</title></foreword><p>A</p></preface>
      <sections/>
      </iso-standard>
    INPUT
    output = <<~OUTPUT
        <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
          <bibdata>
            <ext>
              <doctype>Amendment</doctype>
            </ext>
          </bibdata>
          <boilerplate>
            <legal-statement>
              <p>Boilerplate</p>
            </legal-statement>
          </boilerplate>
          #{PREFACE}
          <foreword displayorder="8" id="_">
         <title id="_">Foreword</title>
         <fmt-title id="_" depth="1">
            <semx element="title" source="_">Foreword</semx>
         </fmt-title>
      </foreword>
      <p displayorder="9">A</p>
          </preface>
          <sections/>
        </iso-standard>
    OUTPUT
    expect(strip_guid(IsoDoc::Iec::PresentationXMLConvert.new(presxml_options)
      .convert("test", input, true)
    .sub(%r{<localized-strings>.*</localized-strings>}m, "")))
      .to be_xml_equivalent_to output
  end
end
