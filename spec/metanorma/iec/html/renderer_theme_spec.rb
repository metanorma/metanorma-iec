# frozen_string_literal: true

require "rspec"
require "nokogiri"
require "metanorma/iec/document"
require "metanorma/iec/html"
require "metanorma/html/generator"
require "tmpdir"

RSpec.describe Metanorma::Iec::Html::Renderer do
  def presentation_document(script: "Latn")
    fixture = File.expand_path(
      "../../../fixtures/iec/iec-rice-fr.presentation.xml", __dir__
    )
    bibdata = Nokogiri::XML(File.read(fixture)).at("//xmlns:bibdata")
    bibdata.at("./xmlns:script").content = script
    Metanorma::Iec::Document::Root.from_xml(<<~XML)
      <metanorma xmlns="https://www.metanorma.org/ns/standoc" type="presentation" flavor="iec">
        #{bibdata.to_xml}
        <sections>
          <clause id="scope" displayorder="1">
            <fmt-title>1 Scope</fmt-title>
            <p id="scope-text">IEC body content stays available.</p>
          </clause>
        </sections>
      </metanorma>
    XML
  end

  let(:document) { presentation_document }
  let(:renderer) do
    instance = described_class.new
    instance.document = document
    instance
  end

  def themes_dir
    File.expand_path("../../../../lib/metanorma/iec/themes", __dir__)
  end

  def theme
    Metanorma::Html::Theme.load(:iec)
  end

  it "registers the IEC theme from this gem" do
    expect(theme).to have_attributes(
      theme_dir: File.join(themes_dir, "iec"), publisher_name: "IEC",
      publishers: ["IEC"]
    )
  end

  it "declares the IEC cover logo" do
    expect(theme.logos.map(&:to_hash)).to eq(
      [{ "publisher" => "IEC", "use" => "cover", "style" => "color-light",
         "file" => "iec-logo.svg" }],
    )
  end

  it "provides a color-light cover logo slot" do
    expect(theme.logo_slots_for("cover").map { |s| [s.use, s.style] })
      .to eq([%w[cover color-light]])
  end

  it "resolves the IEC cover logo file" do
    expect(theme.logo_file(publisher: "IEC", use: "cover",
                           style: "color-light")).to eq("iec-logo.svg")
  end

  it "uses the IEC web palette" do
    expect(Metanorma::Html::Theme.load(:iec)).to have_attributes(
      primary: "#0060aa", accent_deep: "#003863", text_color: "#12375f",
      warm: "#f36f36", dark_bg: "#10161d"
    )
  end

  def selectors
    [
      ".main-section :is(h1, h2, h3, h4, h5, h6) > .caption-label",
      ".main-section .annex-title", ".main-section .TermNum",
      ".main-section p.term-source", ".main-section .note-block",
      ".main-section .example", ".main-section .mn-labeled-list .li-label",
      ".main-section .table-caption", ".main-section table.table-block",
      ".main-section .TableFootnoteRef", ".main-section figcaption",
      ".main-section .footnotes .footnote", ".main-section .biblio-entry",
      '[data-theme="dark"], [data-theme="oled"]',
      ".iec-title-section .cover-title-fr"
    ]
  end

  it "styles the body elements of an IEC document" do
    css = File.read(File.join(themes_dir, "iec", "custom.css"))

    expect(selectors.reject { |selector| css.include?(selector) }).to be_empty
  end

  it "uses the IEC converter's body, heading and code fonts" do
    expect(renderer.theme).to have_attributes(
      font_body: '"Arial", sans-serif', font_sans: '"Arial", sans-serif',
      font_mono: '"Courier New", monospace', font_url: nil
    )
  end

  context "with a simplified-Chinese document" do
    let(:document) { presentation_document(script: "Hans") }

    it "keeps the IEC simplified-Chinese font choice" do
      expect(renderer.theme).to have_attributes(
        font_body: '"Source Han Sans", serif',
        font_sans: '"Source Han Sans", sans-serif',
      )
    end

    it "preserves the registered theme's default font" do
      renderer.theme
      expect(theme.font_body).to eq('"Arial", sans-serif')
    end
  end

  context "when rendering with the IEC theme" do
    let(:page) { Nokogiri::HTML(renderer.generate_full_document(document)) }
    let(:cover) { page.at(".iec-title-section") }

    it "renders one title per language", :aggregate_failures do
      expect(cover).not_to be_nil
      expect(cover.css('.cover-title[lang="en"]').length).to eq(1)
      expect(cover.css('.cover-title-fr[lang="fr"]').length).to eq(1)
    end

    it "renders both localized titles", :aggregate_failures do
      english = cover.at('.cover-title[lang="en"]').text
      french = cover.at('.cover-title-fr[lang="fr"]').text
      expect(english).to include("Cereals and pulses")
      expect(french).to include("Céréales et légumineuses")
    end

    it "renders the draft identity", :aggregate_failures do
      expect(cover.text).to include("TC 34")
      expect(cover.text).to match(/CD.*stage/)
      expect(cover.at(".cover-secretariat")).to be_nil
    end

    it "renders the document body" do
      expect(page.at("#scope-text").text)
        .to eq("IEC body content stays available.")
    end

    it "includes the IEC styles" do
      expect(page.css("style").text).to include(
        "--mn-primary: #0060aa;", "--iec-link: var(--mn-primary);",
        ".iec-cover-identity", '--font-body: "Arial", sans-serif'
      )
    end
  end

  context "with an explicit theme object" do
    let(:explicit_theme) do
      Metanorma::Html::Theme.load(:iec).tap do |custom_theme|
        custom_theme.font_body = '"Organization Font", serif'
      end
    end

    it "keeps the explicit theme object", :aggregate_failures do
      original_dir = explicit_theme.theme_dir
      renderer.generate_full_document(document, theme: explicit_theme)
      expect(renderer.theme).to equal(explicit_theme)
      expect(explicit_theme.font_body).to eq('"Organization Font", serif')
      expect(explicit_theme.theme_dir).to eq(original_dir)
    end
  end

  def render_with_organization_theme
    Dir.mktmpdir("iec-organization-theme") do |dir|
      Dir.mkdir(File.join(dir, "templates"))
      File.write(File.join(dir, "theme.yaml"), "publisher_name: Organization\n")
      template = File.join(dir, "templates", "_standard_cover.html.liquid")
      File.write(template,
                 '<section id="organization-cover">' \
                 "Organization cover</section>")
      Nokogiri::HTML(renderer.generate_full_document(document, theme: dir))
    end
  end

  it "prefers organization templates to IEC defaults", :aggregate_failures do
    page = render_with_organization_theme
    expect(page.at("#organization-cover").text).to eq("Organization cover")
    expect(page.at(".iec-title-section")).to be_nil
    expect(page.at("#scope-text").text)
      .to eq("IEC body content stays available.")
  end
end
