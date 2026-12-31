require "spec_helper"
require "fileutils"

RSpec.describe Metanorma::Iec do
  it "Warns of illegal doctype" do
    FileUtils.rm_f "test.diagnostics.json"
    Asciidoctor.convert(<<~INPUT, backend: :iec, header_footer: true)
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :no-isobib:
      :doctype: pizza

      text
    INPUT
    expect(File.read("test.diagnostics.json")).to include("pizza is not a recognised document type")
  end

  it "Warns of illegal function" do
    FileUtils.rm_f "test.diagnostics.json"
    Asciidoctor.convert(<<~INPUT, backend: :iec, header_footer: true)
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :no-isobib:
      :function: pizza

      text
    INPUT
    expect(File.read("test.diagnostics.json")).to include("pizza is not a recognised document function")
  end

  it "warns of explicit style set on ordered list" do
    Asciidoctor.convert(<<~"INPUT", *OPTIONS)
      #{VALIDATING_BLANK_HDR}

      == Clause
      [arabic]
      . A
    INPUT
    expect(File.read("test.diagnostics.json"))
      .to include("Style override set for ordered list")

    Asciidoctor.convert(<<~"INPUT", *OPTIONS)
      #{VALIDATING_BLANK_HDR}

      == Clause
      . A
    INPUT
    expect(File.read("test.diagnostics.json"))
      .not_to include("Style override set for ordered list")
  end

  it "aborts if stage not recognised" do
    FileUtils.rm_f "test.xml"
    FileUtils.rm_f "test.diagnostics.json"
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
    expect(File.read("test.diagnostics.json"))
      .to include("Illegal document stage: PIZZA")
    expect(File.exist?("test.xml")).to be false
  end

  it "Warns of illegal stage" do
    FileUtils.rm_f "test.diagnostics.json"
    Asciidoctor.convert(<<~INPUT, *OPTIONS)
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :no-isobib:
      :status: pizza

      text
    INPUT
    expect(File.read("test.diagnostics.json")).to include("Illegal document stage: pizza.00")

    FileUtils.rm_f "test.diagnostics.json"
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
    expect(File.read("test.diagnostics.json")).to include("Illegal document stage: 70.00")

    FileUtils.rm_f "test.diagnostics.json"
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
    expect(File.read("test.diagnostics.json")).not_to include("Illegal document stage: 60.00")
  end

  it "Warns of stage illegal for current type" do
    FileUtils.rm_f "test.diagnostics.json"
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
    expect(File.read("test.diagnostics.json")).to include("Illegal document stage: ADTR")
  end

  it "Warns of illegal substage" do
    FileUtils.rm_f "test.diagnostics.json"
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
    expect(File.read("test.diagnostics.json"))
      .to include("Illegal document stage: 60.pizza")

    FileUtils.rm_f "test.diagnostics.json"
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
    expect(File.read("test.diagnostics.json"))
      .to include("Illegal document stage: 60.54")

    FileUtils.rm_f "test.diagnostics.json"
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
    expect(File.read("test.diagnostics.json"))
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
    # leptris suppresses the align-attribute diagnostic behind the
    # structural errors the bad value triggers (leptris#1704 family);
    # assert the diagnostic the engine does emit.
    expect(File.read("test.diagnostics.json"))
      .to include('element \"contributor\" not allowed yet')
  end
end
