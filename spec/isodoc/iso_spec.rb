require "spec_helper"
require "fileutils"

RSpec.describe IsoDoc::Iec do
  FileUtils.rm_f "test.html"

  it "processes isodoc as ISO: Word output" do
    FileUtils.rm_f "test.doc"
    IsoDoc::Iec::WordConvert.new({})
      .convert("test", <<~INPUT, false)
            <iso-standard xmlns="http://riboseinc.com/isoxml">
            <preface><foreword>
            <note>
          <p id="_f06fd0d1-a203-4f3d-a515-0bdba0f8d83f">These results are based on a study carried out on three different types of kernel.</p>
        </note>
            </foreword></preface>
            </iso-standard>
      INPUT
    html = File.read("test.doc", encoding: "utf-8")
    expect(html).to match(%r[\bpre[^{]+\{[^{]+font-family: "Courier New", monospace;]m)
    expect(html).to match(%r[Quote[^{]+\{[^{]+font-family: "Arial", sans-serif;]m)
    expect(html).to match(%r[\.h2Annex[^{]+\{[^{]+font-family: "Arial", sans-serif;]m)
  end

  it "processes examples" do
    input = <<~INPUT
          <iso-standard xmlns="http://riboseinc.com/isoxml">
          <preface><foreword displayorder="1"><fmt-title id="_">FOREWORD</fmt-title>
          <example id="samplecode">
          <fmt-name id="_">EXAMPLE</fmt-name>
        <p>Hello</p>
      </example>
          </foreword></preface>
          </iso-standard>
    INPUT
    doc = <<~OUTPUT
            <body lang="EN-US" link="blue" vlink="#954F72">
        <div class="WordSection2">
          <div>
            <h1 class="ForewordTitle">FOREWORD</h1>
            <div id="samplecode" class="example">
              <p><span class="example_label">EXAMPLE</span><span style="mso-tab-count:1">&#160; </span>Hello</p>
            </div>
          </div>
          <p>&#160;</p>
        </div>
        <p class="section-break">
          <br clear="all" class="section"/>
        </p>
        <div class="WordSection3">
          #{IEC_TITLE1}
        </div>
        <br clear="all" style="page-break-before:left;mso-break-type:section-break"/>
        <div class="colophon"></div>
      </body>
    OUTPUT
    expect(strip_guid(IsoDoc::Iec::WordConvert.new({})
      .convert("test", input, true))
      .sub(/^.*<body/m, "<body")
      .sub(%r{</body>.*$}m, "</body>"))
      .to be_html4_equivalent_to doc
  end

  it "processes sequences of examples" do
    input = <<~INPUT
          <iso-standard xmlns="http://riboseinc.com/isoxml">
          <preface><foreword displayorder="1"><fmt-title id="_">FOREWORD</fmt-title>
          <example id="samplecode">
          <fmt-name id="_">EXAMPLE 1</fmt-name>
        <p>Hello</p>
      </example>
          <example id="samplecode2">
          <fmt-name id="_">EXAMPLE 2</fmt-name>
        <p>Hello</p>
      </example>
          </foreword></preface>
          </iso-standard>
    INPUT

    doc = <<~OUTPUT
        <body lang="EN-US" link="blue" vlink="#954F72">
        <div class="WordSection2">
          <div>
            <h1 class="ForewordTitle">FOREWORD</h1>
            <div id="samplecode" class="example">
              <p><span class="example_label">EXAMPLE  1</span><span style="mso-tab-count:1">&#160; </span>Hello</p>
            </div>
            <div id="samplecode2" class="example">
              <p><span class="example_label">EXAMPLE  2</span><span style="mso-tab-count:1">&#160; </span>Hello</p>
            </div>
          </div>
          <p>&#160;</p>
        </div>
        <p class="section-break">
          <br clear="all" class="section"/>
        </p>
        <div class="WordSection3">
          #{IEC_TITLE1}
        </div>
        <br clear="all" style="page-break-before:left;mso-break-type:section-break"/>
        <div class="colophon"></div>
      </body>
    OUTPUT
    expect(strip_guid(IsoDoc::Iec::WordConvert.new({})
      .convert("test", input, true))
      .sub(/^.*<body/m, "<body")
      .sub(%r{</body>.*$}m, "</body>"))
      .to be_html4_equivalent_to doc
  end
end
