require 'spec_helper'
require 'pathname'

RSpec.describe "Online search suggestions", :type => :aruba do
  include_context "messages"

  context "with no local documentation" do
    let(:no_docs_tlpdb) { Pathname.pwd / "spec/support/no_docs.tlpdb" }

    before(:each) { set_environment_variable "TEXDOC_NO_LOCAL_DOCS", "true" }
    before(:each) { set_environment_variable "TEXDOCS", "{}" }
    before(:each) {
      run_texdoc \
        "-dtlpdb",
        "-c texlive_tlpdb=#{no_docs_tlpdb}",
        "lua-widow-control",
        interactive: true
    }
    before(:each) { close_input }
    before(:each) { stop_all_commands }

    it "says that no documentation is installed and exits successfully on EOF" do
      expect(stderr).to include(
        "You don't appear to have any local documentation installed."
      )
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "with bad fuzzy results" do
    before(:each) { run_texdoc "-vi", "scrgui", interactive: true }

    context "when EOF is sent" do
      before(:each) { close_input }
      before(:each) { stop_all_commands }

      it "says that there are no good matches and exits successfully" do
        expect(stderr).to include(
          'Unfortunately, there are no good matches for "scrgui".'
        )
        expect(last_command_started).to be_successfully_executed
      end
    end

    context "when a number out of range is typed" do
      before(:each) { type "9999" }
      before(:each) { stop_all_commands }

      it "exits successfully without viewing" do
        expect(stderr).not_to include(info_line "View command: ")
        expect(last_command_started).to be_successfully_executed
      end
    end
  end

  context "with bad fuzzy results in list mode" do
    before(:each) { run_texdoc "-il", "scrgui", interactive: true }
    before(:each) { type "\n" }
    before(:each) { stop_all_commands }

    it "exits successfully after RET is typed" do
      expect(last_command_started).to be_successfully_executed
    end
  end
end
