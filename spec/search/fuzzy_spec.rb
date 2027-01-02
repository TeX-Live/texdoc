require 'spec_helper'
require 'pathname'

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

  context "when the closest package name is within fuzzy_level" do
    # use a tlpdb with only one package to make the closest name unique
    let(:test_tlpdb) { Pathname.pwd / "spec/support/metadata.tlpdb" }

    before(:each) {
      run_texdoc "-v", "-c fuzzy_level=1", "-c texlive_tlpdb=#{test_tlpdb}",
        "-lI", "texdoc-spec-metadatX"
    }

    it "shows the results for that package" do
      expect(stderr).to include(info_line "Fuzzy search result: texdoc-spec-metadata")
      expect(stdout).to match(/^ 1 .*babel-code\.pdf$/)
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "when the closest package name is not within fuzzy_level" do
    before(:each) {
      run_texdoc "-v", "-c fuzzy_level=1", "-lI", "some_unknown_name"
    }

    it "shows no results" do
      expect(stderr).not_to include(info_line "Fuzzy search result: ")
      expect(last_command_started).to have_exit_status(3)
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
end
