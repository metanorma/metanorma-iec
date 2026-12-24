require "spec_helper"
require "metanorma-core"
require "fileutils"

RSpec.describe Metanorma::Iec::Processor do
  registry = Metanorma::Registry.instance
  registry.register(Metanorma::Iec::Processor)
  processor = registry.find_processor(:iec)

  inputxml = <<~INPUT
    <metanorma xmlns="https://www.metanorma.org/ns/standoc"  flavor="iec">
    <bibdata type="standard">
    <title language="en" format="text/plain" type="main">English</title>
    <title language="en" format="text/plain" type="title-main">English</title>
    <title language="fr" format="text/plain" type="main">French</title>
    <title language="fr" format="text/plain" type="title-main">French</title>
    <docidentifier type="ISO">ISO DIR 1</docidentifier><docidentifier type="iso-with-lang">ISO DIR 1(F)</docidentifier><docidentifier type="iso-reference">ISO DIR 1(F)</docidentifier>
    <docnumber>1</docnumber>
    <contributor>
    <role type="author"/>
    <organization>
    <name>International Organization for Standardization</name>
    <abbreviation>ISO</abbreviation>
    </organization>
    </contributor>
    <contributor>
    <role type="publisher"/>
    <organization>
    <name>International Organization for Standardization</name>
    <abbreviation>ISO</abbreviation>
    </organization>
    </contributor>
    <language>fr</language>
    <script>Latn</script>
    <status>
    <stage abbreviation="IS">60</stage>
    <substage>60</substage>
    </status>
    <copyright>
    <from>2021</from>
    <owner>
    <organization>
    <name>International Organization for Standardization</name>
    <abbreviation>ISO</abbreviation>
    </organization>
    </owner>
    </copyright>
    <ext>
    <doctype>directive</doctype>
    <subdoctype>vocabulary</subdoctype>
    <editorialgroup>
    <technical-committee/>
    <subcommittee/>
    <workgroup/>
    </editorialgroup>
    <structuredidentifier>
    <project-number>ISO 1</project-number>
    </structuredidentifier>
    <stagename>International standard</stagename>
    </ext>
    </bibdata>
    <boilerplate>
      <legal-statement>
      <p>THIS IS A LEGAL STATEMENT</p>
      </legal-statement>
      <copyright-statement>
        <clause>
          <title>DOCUMENT PROT&#201;G&#201; PAR COPYRIGHT</title>
              <p id="boilerplate-year">&#169; ISO 2021</p>

      <p id="boilerplate-message">
    Droits de reproduction r&#233;serv&#233;s. Sauf indication contraire, aucune partie de cette publication ne
    peut &#234;tre reproduite ni utilis&#233;e sous quelque forme que ce soit et par aucun proc&#233;d&#233;, &#233;lectronique
    ou m&#233;canique, y compris la photocopie, l&#8217;affichage sur l&#8217;internet ou sur un Intranet, sans
    autorisation &#233;crite pr&#233;alable. Les demandes d&#8217;autorisation peuvent &#234;tre adress&#233;es &#224; l&#8217;ISO &#224;
    l&#8217;adresse ci-apr&#232;s ou au comit&#233; membre de l&#8217;ISO dans le pays du demandeur.
      </p>

      <p id="boilerplate-address" align="left">
        ISO copyright office<br/>
        Ch. de Blandonnet 8 &#8226; CP 401<br/>
        CH-1214 Vernier, Geneva, Switzerland<br/>
        Tel.&#160;&#160;+ 41 22 749 01 11<br/>
        Fax&#160;&#160;+ 41 22 749 09 47<br/>
        Email: copyright@iso.org<br/>
        Website: www.iso.org
      </p>
        <p id="boilerplate-place">
        Publi&#233; en Suisse
      </p>
    </clause>
      </copyright-statement>


    </boilerplate>
          <sections>
            <terms id="H" obligation="normative" displayorder="1">
              <fmt-title>1&#xA0; Terms, Definitions, Symbols and Abbreviated Terms</fmt-title>
              <term id="J">
                <fmt-name>1.1</fmt-name>
                <fmt-preferred><p>Term2</p></fmt-preferred>
              </term>
            </terms>
          </sections>
        </metanorma>
  INPUT

  it "registers against metanorma" do
    expect(processor).not_to be nil
  end

  it "registers output formats against metanorma" do
    output = <<~OUTPUT
      [[:doc, "docx"], [:docx, "docx"], [:html, "html"], [:pdf, "pdf"], [:presentation, "presentation.xml"], [:rxl, "rxl"], [:sts, "sts.xml"], [:xml, "xml"]]
    OUTPUT
    expect(processor.output_formats.sort.to_s).to eq output.strip
  end

  it "registers version against metanorma" do
    expect(processor.version.to_s).to match(%r{^Metanorma::Iec })
  end

  it "generates IsoDoc XML from a blank document" do
    input = <<~INPUT
      #{ASCIIDOC_BLANK_HDR}
    INPUT
    output = <<~OUTPUT
          #{blank_hdr_gen}
      <sections/>
      </metanorma>
    OUTPUT
    expect(strip_guid(processor.input_to_isodoc(input, nil)))
      .to be_xml_equivalent_to output
  end

  shared_examples "native DOCX output" do |format, outname|
    before do
      FileUtils.rm_f %w[test.xml test.doc test.docx]
      File.write("test.xml", inputxml)
      allow(IsoDoc::Iec::WordConvert).to receive(:new).and_call_original
      allow(IsoDoc::Iso::Docx::Adapter).to receive(:new).and_call_original
      processor.output(inputxml, "test.xml", outname, format)
    end

    after { FileUtils.rm_f %w[test.xml test.doc test.docx] }

    it "writes a DOCX zip to a .docx file" do
      expect(File.binread("test.docx")).to start_with("PK")
    end

    it "writes no .doc file" do
      expect(File.exist?("test.doc")).to be false
    end

    it "converts through IsoDoc::Iso::Docx::Adapter" do
      expect(IsoDoc::Iso::Docx::Adapter).to have_received(:new)
    end

    it "does not instantiate the legacy WordConvert" do
      expect(IsoDoc::Iec::WordConvert).not_to have_received(:new)
    end
  end

  context "with :docx output" do
    it_behaves_like "native DOCX output", :docx, "test.docx"
  end

  context "with :doc output" do
    it_behaves_like "native DOCX output", :doc, "test.doc"
  end

  it "names the :doc output file .docx" do
    expect(processor.output_formats[:doc]).to eq "docx"
  end

  %i[doc docx].each do |format|
    it "uses presentation XML for :#{format}" do
      expect(processor.use_presentation_xml(format)).to be true
    end
  end

  it "generates STS from Metanorma XML" do
    FileUtils.rm_f "test.xml"
    FileUtils.rm_f "test.sts.xml"
    File.write("test.xml", inputxml)
    processor.output(inputxml, "test.xml", "test.sts.xml", :sts)
    expect(File.exist?("test.sts.xml")).to be true
  end
end
