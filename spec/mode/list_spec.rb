require 'spec_helper'
require 'pathname'

RSpec.describe 'The "list" mode', :type => :aruba do
  include_context "messages"

  let(:mock_viewer) { SpecHelpers::Texdoc::MOCK_VIEWER }

  context "with -I" do
    before(:each) { run_texdoc "-lI", "texlive-en" }

    it "shows the result list without interaction" do
      expect(stdout).to match(/^ 1 .+\n 2 .+$/)
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "with -M" do
    before(:each) { run_texdoc "-lM", "texlive-en" }
  
    it "shows the machine-readable list without interaction" do
      expect(stdout).to match(/^texlive-en\t\d(|\.\d)\t.+$/)
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "in interactive mode" do
    before(:each) { run_texdoc "-vl", "texlive-en", interactive: true }

    context "when RET is typed" do
      before(:each) { type "" }
      before(:each) { stop_all_commands }

      it "views the first item in the list" do
        first_item = stdout[/^ 1 (.*)$/, 1]
        expect(stderr).to include(info_line "View command: #{mock_viewer} \"#{first_item}\"")
        expect(last_command_started).to be_successfully_executed
      end
    end

    context 'when "1" is typed' do
      before(:each) { type "1" }
      before(:each) { stop_all_commands }

      it "views the first item in the list" do
        first_item = stdout[/^ 1 (.*)$/, 1]
        expect(stderr).to include(info_line "View command: #{mock_viewer} \"#{first_item}\"")
        expect(last_command_started).to be_successfully_executed
      end
    end

    context 'when "2" is typed' do
      before(:each) { type "2" }
      before(:each) { stop_all_commands }

      it "views the second item in the list" do
        second_item = stdout[/^ 2 (.*)$/, 1]
        expect(stderr).to include(info_line "View command: #{mock_viewer} \"#{second_item}\"")
        expect(last_command_started).to be_successfully_executed
      end
    end

    context 'when "x" is typed' do
      before(:each) { type "x" }
      before(:each) { stop_all_commands }

      it "exits without viewing" do
        expect(stderr).not_to include(info_line "View command: ")
        expect(last_command_started).to be_successfully_executed
      end
    end
  end

  context "in interactive mode, with more results than max_lines" do
    before(:each) { run_texdoc "-vl", "latex", interactive: true }

    it 'shows only the top 10 (max_lines) results' do
      type ""
      stop_all_commands

      expect(stdout).to match(/\A\d+ results. Only the top 10 are shown below./)
      expect(stdout).to match(/^ 1 (.*)$/)
      expect(stdout).to match(/^10 (.*)$/)
      expect(stdout).not_to match(/^11 (.*)$/)
      expect(last_command_started).to be_successfully_executed
    end

    context "when RET is typed" do
      before(:each) { type "" }
      before(:each) { stop_all_commands }

      it "views the first item in the list" do
        first_item = stdout[/^ 1 (.*)$/, 1]
        expect(stderr).to include(info_line "View command: #{mock_viewer} \"#{first_item}\"")
        expect(last_command_started).to be_successfully_executed
      end
    end

    context 'when "1" is typed' do
      before(:each) { type "1" }
      before(:each) { stop_all_commands }

      it "views the first item in the list" do
        first_item = stdout[/^ 1 (.*)$/, 1]
        expect(stderr).to include(info_line "View command: #{mock_viewer} \"#{first_item}\"")
        expect(last_command_started).to be_successfully_executed
      end
    end

    context 'when "2" is typed' do
      before(:each) { type "2" }
      before(:each) { stop_all_commands }

      it "views the second item in the list" do
        second_item = stdout[/^ 2 (.*)$/, 1]
        expect(stderr).to include(info_line "View command: #{mock_viewer} \"#{second_item}\"")
        expect(last_command_started).to be_successfully_executed
      end
    end

    context 'when "S" is typed' do
      before(:each) { type "S" }
      before(:each) { type "" }
      before(:each) { stop_all_commands }

      it 'shows all the results' do
        num_results = stdout[/\A(\d+) results\./, 1].to_i
        expect(num_results).to be > 10
        # item 11 directly follows the "S to show all results" prompt on the same line
        expect(stdout).to match(/to exit: 11 (.*)$/)
        expect(stdout).to match(/^#{num_results} (.*)$/)
        expect(stdout).not_to match(/^#{num_results + 1} (.*)$/)
        expect(stdout).to include("Enter number of file to view, RET to view 1, anything else to skip:")
        expect(last_command_started).to be_successfully_executed
      end
    end

    context 'when "x" is typed' do
      before(:each) { type "x" }
      before(:each) { stop_all_commands }

      it "exits without viewing" do
        expect(stderr).not_to include(info_line "View command: ")
        expect(last_command_started).to be_successfully_executed
      end
    end
  end

  context "with more than one NAME" do
    it "shows a heading for each NAME" do
      run_texdoc "-lI", "babel-code", "texlive-en"

      expect(stdout.scan(/^\*\*\* .*$/)).to eq([
        "*** Results for: babel-code ***",
        "*** Results for: texlive-en ***",
      ])
      expect(last_command_started).to be_successfully_executed
    end

    it "shows no heading in the machine-readable output" do
      run_texdoc "-lM", "babel-code", "texlive-en"

      expect(stdout).to match(/^babel-code\t/)
      expect(stdout).to match(/^texlive-en\t/)
      expect(stdout).not_to include("***")
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "for documents with metadata" do
    let(:test_tlpdb) { Pathname.pwd / "spec/support/metadata.tlpdb" }

    before(:each) {
      run_texdoc "-sI", "-c texlive_tlpdb=#{test_tlpdb}", "texdoc-spec-metadata"
    }

    it "shows the language and the details below the file name" do
      expect(stdout).to match(/babel\.pdf\n   = \[fr\] User manual$/)
      expect(stdout).to match(/babel-code\.pdf\n   = Code documentation$/)
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "when a number out of range is typed in interactive mode" do
    before(:each) { run_texdoc "-vl", "texlive-en", interactive: true }
    before(:each) { type "9999" }
    before(:each) { stop_all_commands }

    it "exits without viewing" do
      expect(stderr).not_to include(info_line "View command: ")
      expect(last_command_started).to be_successfully_executed
    end
  end
end
