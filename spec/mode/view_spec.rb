require 'spec_helper'

RSpec.describe 'The "view" mode', :type => :aruba do
  include_context "messages"

  context "when a document is found" do
    before(:each) { run_texdoc "-wv", "texlive-en" }

    it 'opens the file without interaction' do
      expect(stderr).to include(info_line "View command: ")
      expect(last_command_started).to be_successfully_executed
    end
  end
end
