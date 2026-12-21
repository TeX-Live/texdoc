require 'os'
require 'spec_helper'
require 'fileutils'

RSpec.describe "Config item", :type => :aruba do
  include_context "messages"
  include_context "texmf"

  context "texlive_tlpdb" do
    context "when set to a custom path" do
      before(:each) {
        run_texdoc "-dtlpdb", "-c texlive_tlpdb=#{ps_tlpdb.to_s}", "texlive-en"
      }

      it "reads the tlpdb from that path" do
        expect(stderr).to include(
          debug_line "tlpdb", "Getting data from tlpdb file #{ps_tlpdb.to_s}")
      end
    end

    context "when set to a nonexistent path" do
      before(:each) { run_texdoc "-dtlpdb", "-c texlive_tlpdb=foo", "texlive-en" }

      it "warns and falls back to the tlpdb in the distribution" do
        expect(stderr).to include(
          warning_line "Specified texlive.tlpdb does not exist: foo")
        expect(stderr).to include(
          warning_line "Fallback to use the texlive.tlpdb in the distribution.")
      end
    end
  end
end
