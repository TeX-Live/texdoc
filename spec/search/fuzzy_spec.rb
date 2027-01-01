require 'spec_helper'

RSpec.describe "Fuzzy search", :type => :aruba do
  include_context "messages"

  context "when the query matches a document" do
    before(:each) { run_texdoc "-v", "texlive-en" }

    it "is not performed" do
      expect(stderr).not_to include(info_line "Fuzzy search result: ")
    end
  end

  context "when the query matches nothing and fuzzy_level > 0" do
    before(:each) { run_texdoc "-v -c fuzzy_level=1", "texlive-eX" }

    it "is performed" do
      expect(stderr).to include(info_line "Fuzzy search result: ")
    end
  end

  context "when the query is in a different case" do
    before(:each) { run_texdoc "-v -c fuzzy_level=1", "TEXLIVE-EX" }

    it "ignores the case difference in the distance" do
      expect(stderr).to include(info_line "Fuzzy search result: ")
    end
  end

  context "when the query matches nothing and fuzzy_level = 0" do
    before(:each) { run_texdoc "-v -c fuzzy_level=0", "texlive-eX" }

    it "is not performed" do
      expect(stderr).not_to include(info_line "Fuzzy search result: ")
    end
  end

  # TODO: check that fuzzy search delivers the correct results
end
