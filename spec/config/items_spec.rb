require 'os'
require 'spec_helper'
require 'fileutils'

RSpec.describe "Config item", :type => :aruba do
  include_context "messages"
  include_context "texmf"

  context "ext_list" do
    context 'when set to "*"' do
      before(:each) { File.write(texdoc_cnf, "ext_list = *\n") }
      before(:each) { run_texdoc "-dscore", "-lI", "texlive-en" }

      it "recognizes the extensions in scoring" do
        expect(stderr).to include(
          debug_line "score",
            "(0da8ec4) New heuristic score: 4.0. Reason: exact match")
        expect(last_command_started).to be_successfully_executed
      end
    end
  end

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

  context "max_lines" do
    context "when set to a non-integer value" do
      before(:each) {
        run_texdoc "-l", "-c max_lines=foo", "latex", interactive: true
      }
      before(:each) { type "x" }
      before(:each) { stop_all_commands }

      it "warns and falls back to the default value" do
        expect(stderr).to include(
          warning_line 'Illegal value "foo" for option "max_lines" from command-line option "-c". Skipping.')
        expect(stdout).to include("Only the top 10 are shown below.")
        expect(last_command_started).to be_successfully_executed
      end
    end
  end
end
