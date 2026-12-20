# frozen_string_literal: true

require "spec_helper"

require "kaleidl"

RSpec.describe "the IEC LADL label-style profile" do
  it "loads and carries its style name" do
    path = File.expand_path("../../lib/metanorma/iec/label_style.lml", __dir__)
    profile = Kaleidl.load_profile(path).to_h
    # kaleidl serves the profile as a Hash (0.1.9+): the LabelStyle
    # instance carries the style's name as a property.
    style = profile["instances"].find { |i| i["type"] == "LabelStyle" }
    expect(style["properties"]["name"]).to eq("Iec Label Style")
  end
end
