require 'spec_helper'

RSpec.describe "The command-line option parser", :type => :aruba do
  include_context "messages"

  context "with a single argument" do
    before(:each) { run_texdoc "texlive-en" }

    it { expect(last_command_started).to be_successfully_executed }
  end

  context "with -D" do
    before(:each) { run_texdoc "-D", "texlive-en" }

    it "activates all debug categories" do
      expect(last_command_started).to be_successfully_executed
      expect(stderr).to include(set_from_cl_line "debug_list=all", "-D")
    end
  end

  context "with --debug" do
    before(:each) { run_texdoc "--debug", "texlive-en" }

    it "activates all debug categories" do
      expect(last_command_started).to be_successfully_executed
      expect(stderr).to include(set_from_cl_line "debug_list=all", "--debug")
    end
  end

  context "with -dconfig" do
    before(:each) { run_texdoc "-dconfig", "texlive-en" }

    it 'activates only the "config" debug category' do
      expect(last_command_started).to be_successfully_executed
      expect(stderr).to include(set_from_cl_line "debug_list=config", "-d")
    end
  end

  context "with --debug=config" do
    before(:each) { run_texdoc "--debug=config", "texlive-en" }

    it 'activates only the "config" debug category' do
      expect(last_command_started).to be_successfully_executed
      expect(stderr).to include(set_from_cl_line "debug_list=config", "--debug")
    end
  end

  context "with -dconfig -lIv" do
    before(:each) { run_texdoc "-dconfig", "-lIv", "texlive-en" }

    it "applies all the given options" do
      expect(last_command_started).to be_successfully_executed
      expect(stderr).to include(set_from_cl_line "debug_list=config", "-d")
      expect(stderr).to include(set_from_cl_line "mode=list", "-l")
      expect(stderr).to include(set_from_cl_line "interact_switch=false", "-I")
      expect(stderr).to include(set_from_cl_line "verbosity_level=3", "-v")
    end
  end

  context "with -dconfig -wmls" do
    before(:each) { run_texdoc "-dconfig", "-wmls", "texlive-en" }

    it "applies only -w and ignores the other mode options" do
      expect(last_command_started).to be_successfully_executed
      expect(stderr).to include(set_from_cl_line "mode=view", "-w")
      expect(stderr).to include(ignore_from_cl_line "mode=mixed", "-m")
      expect(stderr).to include(ignore_from_cl_line "mode=list", "-l")
      expect(stderr).to include(ignore_from_cl_line "mode=showall", "-s")
    end
  end

  context "with -D -Mdconfig" do
    before(:each) { run_texdoc "-D", "-Mdconfig", "texlive-en" }

    it "applies -D and -M and ignores -d" do
      expect(last_command_started).to be_successfully_executed
      expect(stderr).to include(set_from_cl_line "debug_list=all", "-D")
      expect(stderr).to include(set_from_cl_line "machine_switch=true", "-M")
      expect(stderr).to include(ignore_from_cl_line "debug_list=config", "-d")
    end
  end

  context "with -D -c fuzzy_level=0 -qv" do
    before(:each) { run_texdoc "-D", "-c fuzzy_level=0", "-qv", "texlive-en" }

    it "applies -c and -q and ignores -v" do
      expect(last_command_started).to be_successfully_executed
      expect(stderr).to include(set_from_cl_line "fuzzy_level=0", "-c")
      expect(stderr).to include(set_from_cl_line "verbosity_level=0", "-q")
      expect(stderr).to include(ignore_from_cl_line "verbosity_level=3", "-v")
    end
  end

  {
    "--view" => "mode=view",
    "--mixed" => "mode=mixed",
    "--list" => "mode=list",
    "--showall" => "mode=showall",
    "--interact" => "interact_switch=true",
    "--nointeract" => "interact_switch=false",
    "--machine" => "machine_switch=true",
    "--quiet" => "verbosity_level=0",
    "--verbose" => "verbosity_level=3",
  }.each do |opt, config|
    context "with #{opt}" do
      # -f is enough to see the applied settings
      before(:each) { run_texdoc "-dconfig", opt, "-f" }

      it "sets #{config}" do
        expect(stderr).to include(set_from_cl_line config, opt)
        expect(last_command_started).to be_successfully_executed
      end
    end
  end

  context "with -i -lM" do
    before(:each) { run_texdoc "-i", "-lM", "texlive-en" }

    it "never prompts because -M implies -I" do
      expect(stdout).not_to include("Enter number of file to view")
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "with -ddocfile" do
    before(:each) { run_texdoc "-ddocfile", "-lI", "texlive-en" }

    it 'activates the "search" debug category as well' do
      expect(stderr).to include(debug_line "docfile")
      expect(stderr).to include(debug_line "search")
      expect(stderr).not_to include(debug_line "score")
    end
  end

  context "with -dconfig" do
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it 'activates the "files" debug category as well' do
      expect(stderr).to include(debug_line "config")
      expect(stderr).to include(debug_line "files", "Configuration file(s):")
      expect(stderr).not_to include(debug_line "search")
    end
  end

  context "with -D texlive-en -l" do
    before (:each) { run_texdoc "-D", "texlive-en", "-l" }

    it "treats the trailing -l as a non-option argument" do
      expect(stderr).to include(
        debug_line "search", "Searching documents for pattern \"texlive-en\"")
      expect(stderr).to include(
        debug_line "search", "Searching documents for pattern \"-l\"")
    end
  end

  context "with -D -- -texlive-en" do
    before (:each) { run_texdoc "-D", "--", "-texlive-en" }

    it "treats arguments after -- as non-option arguments" do
      expect(stderr).to include(
        debug_line "search", "Searching documents for pattern \"-texlive-en\"")
    end
  end

  # warnings
  context "with an unknown debug category" do
    before(:each) { run_texdoc "-dfoo", "-lI", "texlive-en" }

    it "shows a warning" do
      expect(stderr).to include(warning_line 'Unknown debug category "foo".')
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "with an argument for -c not in the form of NAME=VALUE" do
    before(:each) { run_texdoc "-cfoo", "-lI", "texlive-en" }

    it "shows a warning" do
      expect(stderr).to include(
        warning_line 'Invalid argument "foo" for Option -c. Ignoring.')
      expect(last_command_started).to be_successfully_executed
    end
  end

  # error cases
  context "without any options or arguments" do
    before(:each) { run_texdoc }

    it 'fails with the "no action" error' do
      expect(last_command_started).to have_exit_status(2)
      expect(stderr).to include(error_line "No action specified.")
      expect(stderr).to include(error_line msg_usage)
    end
  end

  context "with a missing argument for option -d" do
    before(:each) { run_texdoc "-d" }

    it "fails with a parser error" do
      expect(last_command_started).to have_exit_status(1)
      expect(stderr).to include(error_line "Option -d requires an argument.")
    end
  end

  context "with a missing argument for option -c" do
    before(:each) { run_texdoc "-c" }

    it "fails with a parser error" do
      expect(last_command_started).to have_exit_status(1)
      expect(stderr).to include(error_line "Option -c requires an argument.")
    end
  end

  context "with a missing argument for option -c, followed by other options" do
    before(:each) { run_texdoc "-c", "--help" }

    it "fails with a parser error" do
      expect(last_command_started).to have_exit_status(1)
      expect(stderr).to include(error_line "Option -c requires an argument.")
    end
  end

  # https://github.com/TeX-Live/texdoc/issues/121
  context "with a missing argument for option -d, followed by other options" do
    before(:each) { run_texdoc "-d", "--files" }

    it "fails with a parser error" do
      expect(last_command_started).to have_exit_status(1)
      expect(stderr).to include(error_line "Option -d requires an argument.")
    end
  end

  # https://github.com/TeX-Live/texdoc/issues/121
  context "with a missing argument for option -c, followed by --" do
    before(:each) { run_texdoc "-c", "--", "texlive-en" }

    it "fails with a parser error" do
      expect(last_command_started).to have_exit_status(1)
      expect(stderr).to include(error_line "Option -c requires an argument.")
    end
  end

  context "with an unknown option" do
    before(:each) { run_texdoc "-x" }

    it "fails with a parser error" do
      expect(last_command_started).to have_exit_status(2)
      expect(stderr).to include(error_line "unknown option: -x")
    end
  end

  # https://github.com/TeX-Live/texdoc/issues/110
  context "with -=" do
    before(:each) { run_texdoc "-=" }

    it "fails with a parser error" do
      expect(last_command_started).to have_exit_status(2)
      expect(stderr).to include(error_line "unknown option: -=")
    end
  end
end
