require 'os'
require 'spec_helper'

RSpec.describe "The operating system locale", :type => :aruba do
  include_context "messages"

  if OS.mac?
    context "when LC_ALL is set on macOS" do
      before(:each) { set_environment_variable "LC_ALL", "en_US.UTF-8" }
      before(:each) { run_texdoc "-dconfig", "texlive-en" }

      it "is ignored" do
        expect(stderr).to include(
          debug_line "config",
            "Ignoring \"lang=en\" from operating system locale.")
      end
    end
  end
end
