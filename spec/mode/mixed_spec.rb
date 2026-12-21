require 'spec_helper'

RSpec.describe 'The "mixed" mode', :type => :aruba do
  include_context "messages"

  context "when there is more than one result" do
    before(:each) { run_texdoc "-mI", "texlive-en" }

    it "shows the result list" do
      expect(stdout).to match(/^ 1 .+\n 2 .+$/)
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "when there is exactly one result" do
    before(:each) { run_texdoc "-c ext_list=pdf", "-mvI", "kpathsea" }
  
    it 'opens the file without interaction' do
      expect(stderr).to include(info_line "View command: ")
      expect(last_command_started).to be_successfully_executed
    end
  end

  # Other behaviors are the same as in the "list" or "view" mode.
  # Thus, we omit those checks here.
end
