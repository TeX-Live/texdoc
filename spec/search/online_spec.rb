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
        "lua-widow-control"
    }

    it 'says that no documentation is installed' do
      expect(stderr).to include(
        "You don't appear to have any local documentation installed."
    )
    end
  end

  context "with bad fuzzy results" do
    before(:each) { run_texdoc "-i", "scrgui" }

    it 'says that there are no good matches' do
      expect(stderr).to include(
        'Unfortunately, there are no good matches for "scrgui".'
    )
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
