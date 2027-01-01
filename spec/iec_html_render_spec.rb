# frozen_string_literal: true

require "spec_helper"
require "metanorma/iec/document"
require "metanorma/iec/html"
require "metanorma/html/generator"

# The renderer registration contract: the IEC root must dispatch —
# an unregistered root renders reader chrome with no document body.
RSpec.describe "Metanorma::Iec::Html::Renderer" do
  let(:fixture) do
    Dir[File.expand_path("fixtures/**/*presentation*.xml", __dir__)].first
  end

  let(:rice_model) do
    path = File.join(__dir__, "fixtures/iec/iec-rice-fr.presentation.xml")
    Metanorma::Iec::Document::Root.from_xml(File.read(path, encoding: "utf-8"))
  end

  it "renders the IEC root to a document body, not an empty shell" do
    skip "no presentation fixture" unless fixture

    model = Metanorma::Iec::Document::Root.from_xml(
      File.read(fixture, encoding: "utf-8"),
    )
    html = Metanorma::Html::Generator.generate(model)
    page = Nokogiri::HTML(html)
    page.css("header, nav, .header-actions, button, kbd").remove

    expect(page.css("p").size).to be > 5,
                                  "document body rendered no content (root dispatch missing)"
    expect(page.at("body").text).to include("IEC")
  end

  it "is the renderer the flavor registry resolves" do
    entry = Metanorma::Core::Flavors.find(:iec)
    expect(entry.renderers[:html].call(nil)).to eq(Metanorma::Iec::Html::Renderer)
  end

  it "renders the metanorma-document IEC theme", :aggregate_failures do
    page = Nokogiri::HTML(Metanorma::Html::Generator.generate(rice_model))

    expect(page.css("style").text).to include("--mn-primary: #004a83;")
    expect(page.at('[aria-label="IEC logo"]')).not_to be_nil
    expect(page.at('[aria-label="ISO logo"]')).to be_nil
  end

  it "names the stage alone on the cover of a draft" do
    page = Nokogiri::HTML(Metanorma::Html::Generator.generate(rice_model))

    expect(page.at(".cover-stage").text.strip).to eq("CD stage")
  end

  it "prints the legal notes once, in the foreword", :aggregate_failures do
    page = Nokogiri::HTML(Metanorma::Html::Generator.generate(rice_model))
    note = "La Commission Electrotechnique Internationale (IEC) est"

    expect(page.at("body").text.scan(note).size).to eq(1)
    expect(page.at(".boilerplate-copyright").text).not_to include(note)
  end

  it "honors an explicit theme override" do
    theme = Metanorma::Html::Theme.load(:iec)
    theme.primary = "#123456"
    html = Metanorma::Html::Generator.generate(rice_model, theme: theme)
    page = Nokogiri::HTML(html)

    expect(page.css("style").text).to include("--mn-primary: #123456;")
  end
end
