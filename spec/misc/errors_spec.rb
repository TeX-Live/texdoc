require 'spec_helper'

RSpec.describe "Errors", :type => :aruba do
  include_context "messages"

  context "when no document can be found for the input" do
    let(:nonexist_pkg) { "some_unknown_name" }

    context "in view mode" do
      before(:each) { run_texdoc nonexist_pkg, interactive: true }

      context "when EOF is sent" do
        before(:each) { close_input }
        before(:each) { stop_all_commands }

        it "reports that there are no good matches and exits successfully" do
          expect(stderr).to include("Unfortunately, there are no good matches for")
          expect(last_command_started).to be_successfully_executed
        end
      end

      context 'when "1" is typed' do
        before(:each) { type "1" }
        before(:each) { stop_all_commands }

        it "reports that there are no good matches and exits successfully" do
          expect(stderr).to include("Unfortunately, there are no good matches for")
          expect(last_command_started).to be_successfully_executed
        end
      end
    end

    context "in mixed mode" do
      before(:each) { run_texdoc '-m', nonexist_pkg, interactive: true }

      context "when EOF is sent" do
        before(:each) { close_input }
        before(:each) { stop_all_commands }

        it "reports that there are no good matches and exits successfully" do
          expect(stderr).to include("Unfortunately, there are no good matches for")
          expect(last_command_started).to be_successfully_executed
        end
      end

      context 'when "1" is typed' do
        before(:each) { type "1" }
        before(:each) { stop_all_commands }

        it "reports that there are no good matches and exits successfully" do
          expect(stderr).to include("Unfortunately, there are no good matches for")
          expect(last_command_started).to be_successfully_executed
        end
      end
    end
  end

  context "when no document can be found without interaction" do
    ["-I", "-M", "-lI", "-lM"].each do |opt|
      context "with #{opt}" do
        before(:each) { run_texdoc opt, "some_unknown_name" }

        it "apologizes and fails with exit status 3" do
          expect(stderr).to include(
            'Sorry, no local documentation found for "some_unknown_name".')
          expect(last_command_started).to have_exit_status(3)
        end
      end
    end
  end

  context "when no document can be found for one of the NAMEs without interaction" do
    # the unknown name is tested at each position
    [
      ["some_unknown_name", "texlive-en"],
      ["texlive-en", "some_unknown_name"],
    ].each do |names|
      context "with #{names.join(" ")}" do
        before(:each) { run_texdoc "-lM", *names }

        it "shows the results for the other NAME and fails with exit status 3" do
          expect(stdout).to match(/^texlive-en\t/)
          expect(stderr).to include(
            'Sorry, no local documentation found for "some_unknown_name".')
          expect(last_command_started).to have_exit_status(3)
        end
      end
    end
  end

  context "when no document can be found for any of the NAMEs without interaction" do
    before(:each) { run_texdoc "-I", "some_unknown_name", "another_unknown_name" }

    it "apologizes for each NAME and fails with exit status 3" do
      expect(stderr).to include(
        'Sorry, no local documentation found for "some_unknown_name".')
      expect(stderr).to include(
        'Sorry, no local documentation found for "another_unknown_name".')
      expect(last_command_started).to have_exit_status(3)
    end
  end
end
