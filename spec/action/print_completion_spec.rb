require 'spec_helper'

RSpec.describe 'The "print completion" action', :type => :aruba do
  include_context "messages"

  context "with --print-completion zsh" do
    before(:each) { run_texdoc "--print-completion zsh" }

    it "prints the zsh completion" do
      expect(stdout).to include("compdef __texdoc texdoc")
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "with --print-completion=zsh" do
    before(:each) { run_texdoc "--print-completion=zsh" }

    it "prints the zsh completion" do
      expect(stdout).to include("compdef __texdoc texdoc")
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "without any argument" do
    before(:each) { run_texdoc "--print-completion" }

    it 'fails with the "missing shell operand" error' do
      expect(last_command_started).to have_exit_status(2)
      expect(stderr).to include(error_line "Missing shell operand to --print-completion.")
      expect(stderr).to include(error_line msg_usage)
    end
  end

  context "with an unsupported shell" do
    before(:each) { run_texdoc "--print-completion unrealistic-sh" }

    it 'fails with the "not supported" error' do
      expect(last_command_started).to have_exit_status(1)
      expect(stderr).to include(error_line "unrealistic-sh is currently not supported.")
    end
  end

end
