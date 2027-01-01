require 'spec_helper'

RSpec.describe "The distributed texdoc.cnf", :type => :aruba do
  include_context "messages"
  include_context "texmf"

  context "when loaded" do
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it "is loaded without syntax errors" do
      expect(stderr).not_to include(
        warning_line "syntax error in #{normalize_path(texdoc_dist_cnf)}")
      expect(stderr).to include(
        set_from_file_line "lastfile_switch=true", texdoc_dist_cnf)
      expect(stderr).to include(
        debug_line "files", "active\t#{normalize_path(texdoc_dist_cnf)}")
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "when lastfile_switch is set in the personal texdoc.cnf" do
    let(:config_content) {
      <<~EOF
        lastfile_switch = true
      EOF
    }

    before(:each) { File.write(texdoc_cnf, config_content) }
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it "is disabled" do
      expect(stderr).to include(
        set_from_file_line "lastfile_switch=true", texdoc_cnf)
      expect(stderr).to include(
        debug_line "files", "disabled\t#{normalize_path(texdoc_dist_cnf)}")
      expect(last_command_started).to be_successfully_executed
    end
  end

  # Note: use only queries whose best results are the same in scheme-small (CI)
  # and scheme-full. To check all aliases, use "rake check_aliases" instead.
  context "when searching with its aliases and score adjustments" do
    {
      "tikz" => "/pgfmanual.pdf",             # alias
      "scrartcl" => "/scrguide-en.pdf",       # alias
      "graphicx" => "/grfguide.pdf",          # alias
      "fontenc" => "/encguide.pdf",           # alias with a score
      "inputenc" => "/latex/base/inputenc.pdf",  # adjscore
    }.each do |query, expected|
      context "for #{query}" do
        before(:each) { run_texdoc "-lM", query }

        it "ranks #{expected} first" do
          best_result = stdout.lines.first.to_s.split("\t")[2].to_s.gsub("\\", "/")
          expect(best_result).to end_with(expected)
        end
      end
    end
  end
end
