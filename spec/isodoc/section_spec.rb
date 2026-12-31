require "spec_helper"

RSpec.describe Metanorma::Presentation do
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
    expect(strip_guid(Metanorma::Iec::Presentation::XMLConvert.new(presxml_options)
      .convert("test", input, true))).to be_xml_equivalent_to output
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
    expect(strip_guid(Metanorma::Iec::Presentation::XMLConvert.new(presxml_options)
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
    expect(strip_guid(Metanorma::Iec::Presentation::XMLConvert.new(presxml_options)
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
    expect(strip_guid(Metanorma::Iec::Presentation::XMLConvert.new(presxml_options)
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
    expect(strip_guid(Metanorma::Iec::Presentation::XMLConvert.new(presxml_options)
      .convert("test", input, true)
    .sub(%r{<localized-strings>.*</localized-strings>}m, "")))
      .to be_xml_equivalent_to output
  end
end
