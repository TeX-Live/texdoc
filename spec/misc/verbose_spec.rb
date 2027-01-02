require 'spec_helper'

RSpec.describe "Verbose output", :type => :aruba do
  include_context "messages"

  context "when a document is found" do
    before(:each) { run_texdoc "-v", "texlive-en" }

    it 'shows the view command and the environment settings' do
      info_viewcmd = info_line "View command: .+"
      info_env = info_line "Setting environment LC_CTYPE to: .+"
      expect(stderr).to match(Regexp.new(
        "^" + info_viewcmd + '\n' + info_env + '\Z'))
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "if no good result is found" do
    before(:each) { run_texdoc "-lIv", "-c ext_list=md", "times" }

    it "shows a warning" do
      expect(stderr).to include(
        warning_line "No good result found, showing all results.")
    end
  end

  context "with -q" do
    before(:each) { run_texdoc "-q", "-cfoo", "-lI", "texlive-en" }

    it "suppresses warnings" do
      expect(stderr).not_to include("texdoc warning:")
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "with -q and a debug option" do
    before(:each) { run_texdoc "-q", "-dview", "texlive-en" }

    it "is activated because debug options imply -v" do
      expect(stderr).to include(info_line "View command: ")
      expect(last_command_started).to be_successfully_executed
    end
  end
end
