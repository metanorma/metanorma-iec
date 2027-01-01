require "spec_helper"
require "fileutils"
require "json"

RSpec.describe Metanorma::Iec do
  before { FileUtils.rm_f %w[test.diagnostics.json test.xml] }

  # Every message of the validation report, one a line.
  def diagnostics
    report = JSON.parse(File.read("test.diagnostics.json", encoding: "utf-8"))
    report["diagnostics"].map { |d| d["message"] }.join("\n")
  end

  it "Warns of illegal doctype" do
    Asciidoctor.convert(<<~INPUT, backend: :iec, header_footer: true)
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :no-isobib:
      :doctype: pizza

      text
    INPUT
    expect(diagnostics).to include("pizza is not a recognised document type")
  end

  it "Warns of illegal function" do
    Asciidoctor.convert(<<~INPUT, backend: :iec, header_footer: true)
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :no-isobib:
      :function: pizza

      text
    INPUT
    expect(diagnostics)
      .to include("pizza is not a recognised document function")
  end

  it "warns of explicit style set on ordered list" do
    Asciidoctor.convert(<<~"INPUT", *OPTIONS)
      #{VALIDATING_BLANK_HDR}

      == Clause
      [arabic]
      . A
    INPUT
    expect(diagnostics)
      .to include("Style override set for ordered list")

    Asciidoctor.convert(<<~"INPUT", *OPTIONS)
      #{VALIDATING_BLANK_HDR}

      == Clause
      . A
    INPUT
    expect(diagnostics)
      .not_to include("Style override set for ordered list")
  end

  it "aborts if stage not recognised" do
    begin
      input = <<~INPUT
        = Document title
        Author
        :docfile: test.adoc
        :nodoc:
        :no-isobib:
        :docstage: PIZZA

        text
      INPUT
      Asciidoctor.convert(input, *OPTIONS)
    rescue Error
    end
    expect(diagnostics)
      .to include("Illegal document stage: PIZZA")
    expect(File.exist?("test.xml")).to be false
  end

  it "Warns of illegal stage" do
    Asciidoctor.convert(<<~INPUT, *OPTIONS)
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :no-isobib:
      :status: pizza

      text
    INPUT
    expect(diagnostics).to include("Illegal document stage: pizza.00")

    begin
    Asciidoctor.convert(<<~INPUT, *OPTIONS)
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :no-isobib:
      :status: 70

      text
    INPUT
    rescue Error
    end
    expect(diagnostics).to include("Illegal document stage: 70.00")

    begin
    Asciidoctor.convert(<<~INPUT, *OPTIONS)
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :no-isobib:
      :status: 60

      text
    INPUT
    rescue Error
    end
    expect(diagnostics).not_to include("Illegal document stage: 60.00")
  end

  it "Warns of stage illegal for current type" do
    begin
    Asciidoctor.convert(<<~INPUT, *OPTIONS)
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :no-isobib:
      :status: ADTR
      :doctype: technical-specification

      text
    INPUT
    rescue Error
    end
    expect(diagnostics).to include("Illegal document stage: ADTR")
  end

  it "Warns of illegal substage" do
    Asciidoctor.convert(<<~INPUT, *OPTIONS)
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :no-isobib:
      :status: 60
      :docsubstage: pizza

      text
    INPUT
    expect(diagnostics)
      .to include("Illegal document stage: 60.pizza")

    begin
      input = <<~INPUT
        = Document title
        Author
        :docfile: test.adoc
        :nodoc:
        :no-isobib:
        :status: 60
        :docsubstage: 54

        text
      INPUT
      expect do
        Asciidoctor.convert(input, *OPTIONS)
      end.not_to raise_error(Error)
    rescue Error
    end
    expect(File.exist?("test.xml")).to be false
    expect(diagnostics)
      .to include("Illegal document stage: 60.54")

    Asciidoctor.convert(<<~INPUT, *OPTIONS)
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :no-isobib:
      :status: 60
      :docsubstage: 60

      text
    INPUT
    expect(diagnostics)
      .not_to include("Illegal document stage: 60.60")
  end

  it "validates document against Metanorma XML schema" do
    Asciidoctor.convert(<<~"INPUT", *OPTIONS)
      = A
      X
      :docfile: test.adoc
      :no-pdf:

      [align=mid-air]
      Para
    INPUT
    expect(diagnostics).to include(
      'element "contributor" not allowed yet',
      'value of attribute "align" is invalid',
    )
  end
end
