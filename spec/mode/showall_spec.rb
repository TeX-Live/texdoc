require 'spec_helper'

RSpec.describe 'The "showall" mode', :type => :aruba do
  include_context "messages"
  include_context "texmf"

  context "with -I" do
    before(:each) { run_texdoc "-sI", "texlive-en" }

    it "shows the result list without interaction" do
      expect(stdout).to match(/^ 1 .+\n 2 .+$/)
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "with -M" do
    before(:each) { run_texdoc "-sM", "xetex" }
  
    it "shows the machine-readable list without interaction" do
      expect(stdout).to match(/^xetex\t\d(|\.\d)\t.+$/)
      expect(last_command_started).to be_successfully_executed
    end

    it 'includes "bad" results as well' do
      expect(stdout).to match(/^xetex\t-\d(|\.\d)\t.+$/)
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "when there are documents with a score of -100 or less" do
    before(:each) { File.write(texdoc_cnf, "adjscore texdoc-spec-killed = -1000\n") }
    before(:each) {
      FileUtils.touch(ps_texmf_home / "doc/sample/texdoc-spec-good.pdf")
      FileUtils.touch(ps_texmf_home / "doc/sample/texdoc-spec-killed.pdf")
    }
    before(:each) { run_texdoc "-sM", "texdoc-spec" }

    it "does not show them" do
      expect(stdout).to include("texdoc-spec-good.pdf")
      expect(stdout).not_to include("texdoc-spec-killed.pdf")
      expect(last_command_started).to be_successfully_executed
    end
  end

  # Other interactive behaviors are exactly the same as in the "list" mode.
  # Thus, we omit those checks here.
end
