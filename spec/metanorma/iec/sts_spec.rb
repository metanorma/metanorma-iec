# frozen_string_literal: true

require "metanorma/iec"

RSpec.describe Metanorma::Iec::Sts do
  let(:presentation_xml) do
    <<~XML
      <metanorma xmlns="https://www.metanorma.org/ns/iso" type="presentation">
        <bibdata type="standard">
          <title language="en" type="main">Test IEC document</title>
          <docidentifier type="IEC">IEC 99999:2026</docidentifier>
          <edition>1</edition>
          <language>en</language>
          <script>Latn</script>
          <status><stage>40</stage><substage>60</substage></status>
          <contributor><role type="publisher"/><organization><name>International Electrotechnical Commission</name><abbreviation>IEC</abbreviation></organization></contributor>
          <copyright><owner><organization><abbreviation>IEC</abbreviation></organization></owner></copyright>
        </bibdata>
        <sections>
          <clause id="c1" obligation="normative" displayorder="1"><title>Scope</title></clause>
        </sections>
      </metanorma>
    XML
  end
  let(:terms_xml) do
    replace_scope(<<~XML.chomp)
      <clause id="c1" type="terms" obligation="normative" displayorder="1"><title>Terms</title>
        <term id="paddy" anchor="paddy"><fmt-name><span class="fmt-caption-label"><span class="fmt-autonum">3</span><span class="fmt-autonum-delim">.</span><span class="fmt-autonum">1</span></span></fmt-name><fmt-xref-label>3.1</fmt-xref-label><preferred><expression><name>paddy</name></expression></preferred></term>
      </clause>
    XML
  end
  let(:term_cross_reference_xml) do
    replace_scope(<<~XML.chomp)
      <clause id="c1" type="terms" obligation="normative" displayorder="1"><title>Terms</title>
        <term id="paddy" anchor="paddy"><fmt-name><span class="fmt-caption-label"><span class="fmt-autonum">3</span><span class="fmt-autonum-delim">.</span><span class="fmt-autonum">1</span></span></fmt-name><fmt-xref-label>3.1</fmt-xref-label><preferred><expression><name>paddy</name></expression></preferred></term>
        <term id="husked" anchor="husked"><fmt-name><span class="fmt-caption-label"><span class="fmt-autonum">3</span><span class="fmt-autonum-delim">.</span><span class="fmt-autonum">2</span></span></fmt-name><fmt-xref-label>3.2</fmt-xref-label><preferred><expression><name>husked</name></expression></preferred><definition><verbal-definition><p>from <xref target="paddy" style="short"/></p></verbal-definition></definition></term>
      </clause>
    XML
  end
  let(:nbsp_xml) do
    replace_scope(<<~XML.chomp)
      <clause id="c1" obligation="normative" displayorder="1"><title>Scope</title><p id="p1">Part\u00A02 applies to Table\u00A03.</p></clause>
    XML
  end

  def replace_scope(clause)
    presentation_xml.sub(%r{<clause id="c1".*?</clause>}, clause)
  end

  it "resolves the IEC profile through the shared engine registry" do
    profile = described_class::Profile.instance
    expect(profile.name).to eq(:iec)
    expect(Metanorma::Document::Sts::Profiles.resolve(:iec)).to eq(profile)
    expect(profile.reader_class).to eq(Metanorma::Iec::Document::Root)
  end

  it "converts an IEC document to NISO STS through the shared engine" do
    model = described_class.convert_to_model(presentation_xml)
    expect(model).to respond_to(:to_xml)
    xml = described_class.convert(presentation_xml)
    expect(xml).to include("<standard")
    expect(xml).to include("Test IEC document")
  end

  it "keys term sections on the presentation term number" do
    expect(described_class.convert(terms_xml))
      .to include(%(<term-sec id="sec_3.1">))
  end

  it "types term-entry cross-references" do
    expect(described_class.convert(term_cross_reference_xml)).to include(
      %(<xref ref-type="custom" custom-type="term-entry" rid="term_3.1">),
    )
  end

  it "keeps no-break spaces in standard references" do
    expect(described_class.convert(nbsp_xml))
      .to include("Part\u00A02 applies to Table\u00A03.")
  end

  it "builds the IEC std-ident and std-org from the publisher" do
    expect(described_class.convert(presentation_xml)).to include(
      "<originator>IEC</originator>", "<std-org-abbrev>IEC</std-org-abbrev>"
    )
  end

  it "declares the IEC/ISO coding profile in processing-meta" do
    expect(described_class.convert(presentation_xml)).to include(
      %(<processing-meta tagset-family="sts" base-tagset="interchange"),
    )
  end

  it "validates IEC output against the IEC/ISO coding guideline rules" do
    xml = described_class.convert(presentation_xml)
    expect(described_class.validate(xml).errors.map(&:rule_id))
      .to eq(Metanorma::Iso::Sts.validate(xml).errors.map(&:rule_id))
  end

  it "points LABEL_STYLE at the canonical label_style.lml and keeps no ladl/ duplicate" do
    canonical = File.expand_path("../../../lib/metanorma/iec/label_style.lml", __dir__)
    expect(described_class::LABEL_STYLE).to eq(canonical)
    expect(File.exist?(canonical)).to be(true)
    expect(File.exist?(File.join(File.dirname(canonical), "ladl", "iec_label_style.lml"))).to be(false)
  end

  it "loads the canonical IEC label style profile through the kaleidl engine" do
    profile = described_class.label_profile
    style = profile["instances"].find { |i| i["type"] == "LabelStyle" }
    expect(style["properties"]["name"]).to eq("Iec Label Style")
  end
end
