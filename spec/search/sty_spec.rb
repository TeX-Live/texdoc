require 'spec_helper'

# https://github.com/TeX-Live/texdoc/issues/39
RSpec.describe "Document search for .sty files", :type => :aruba do
  include_context "messages"
  include_context "texmf"

  before(:each) {
    FileUtils.mkdir_p(ps_texmf_home / "tex/latex/texdoc-spec")
    FileUtils.touch(ps_texmf_home / "tex/latex/texdoc-spec/texdoc-spec.sty")
  }

  context "with the extension in the query" do
    before(:each) { run_texdoc "-ddocfile,view", "texdoc-spec.sty" }

    it "finds the .sty file and opens it with viewer_txt" do
      expect(stderr).to match(/#{debug_line "docfile"} \(\h+\) name: .*texdoc-spec\.sty$/)
      expect(stderr).to match(/#{debug_line "docfile"} \(\h+\) sources: sty$/)
      expect(stderr).to include(
        debug_line "view", 'Using "viewer_txt" to open the file.')
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "without the extension in the query" do
    before(:each) { run_texdoc "-lI", "-ddocfile", "-c fuzzy_level=0", "texdoc-spec" }

    it "does not find the .sty file" do
      expect(stderr).not_to include("sources: sty")
      expect(last_command_started).to have_exit_status(3)
    end
  end
end
