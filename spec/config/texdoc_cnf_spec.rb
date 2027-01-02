require 'spec_helper'

RSpec.describe "texdoc.cnf", :type => :aruba do
  include_context "messages"
  include_context "texmf"

  context "with valid config lines" do
    let(:config_content) {
      <<~EOF
        suffix_list = foo, bar, baz
        fuzzy_level = 1
        online_url = https://ctan.org
        lastfile_switch = false
      EOF
    }

    before(:each) { File.write(texdoc_cnf, config_content) }
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it "applies the settings" do
      expect(stderr).to include(
        set_from_file_line "suffix_list=foo, bar, baz", texdoc_cnf)
      expect(stderr).to include(
        set_from_file_line "fuzzy_level=1", texdoc_cnf)
      expect(stderr).to include(
        set_from_file_line "online_url=https://ctan.org", texdoc_cnf)
      expect(stderr).to include(
        set_from_file_line "lastfile_switch=false", texdoc_cnf)
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "with a trailing backslash" do
    let(:config_content) {
      <<~EOF
        suffix_list = foo, bar, baz, \\
                      foobar
      EOF
    }

    before(:each) { File.write(texdoc_cnf, config_content) }
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it "continues the line" do
      expect(stderr).to include(
        set_from_file_line "suffix_list=foo, bar, baz, foobar", texdoc_cnf)
    end
  end

  context "with an invalid line" do
    let(:config_content) {
      <<~EOF
        XXX
      EOF
    }

    before(:each) { File.write(texdoc_cnf, config_content) }
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it "warns about a syntax error" do
      expect(stderr).to include(
        warning_line "syntax error in #{normalize_path(texdoc_cnf)}")
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "with illegal values and an unknown item" do
    let(:config_content) {
      <<~EOF
        fuzzy_level = foo
        max_lines = 1.5
        machine_switch = yes
        unknown_item = bar
      EOF
    }

    before(:each) { File.write(texdoc_cnf, config_content) }
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    def skip_line msg, line
      warning_line "#{msg} in file \"#{normalize_path(texdoc_cnf)}\" on line #{line}. Skipping."
    end

    it "warns about them and uses the default values" do
      expect(stderr).to include(
        skip_line 'Illegal value "foo" for option "fuzzy_level"', 1)
      expect(stderr).to include(
        skip_line 'Illegal value "1.5" for option "max_lines"', 2)
      expect(stderr).to include(
        skip_line 'Illegal value "yes" for option "machine_switch"', 3)
      expect(stderr).to include(
        skip_line 'Unknown option "unknown_item"', 4)

      ["fuzzy_level=3", "max_lines=10", "machine_switch=false"].each do |default|
        expect(stderr).to include(
          debug_line "config", "Setting \"#{default}\" from built-in defaults")
      end
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "with an item also set by a command-line option" do
    let(:config_content) {
      <<~EOF
        machine_switch = false
      EOF
    }

    before(:each) { File.write(texdoc_cnf, config_content) }
    before(:each) { run_texdoc "-dconfig", "-lI", "-M", "texlive-en" }

    it "is overridden by the command-line option" do
      expect(stderr).to include(
        set_from_cl_line "machine_switch=true", "-M")
      expect(stderr).to include(
        ignore_from_file_line "machine_switch=false", texdoc_cnf)
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "with an item also set by an environment variable" do
    let(:config_content) {
      <<~EOF
        lang = en
      EOF
    }

    before(:each) { set_environment_variable "LANGUAGE_texdoc", "ja" }
    before(:each) { File.write(texdoc_cnf, config_content) }
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it "is overridden by the environment variable" do
      expect(stderr).to include(
        set_from_env_line "lang=ja", "LANGUAGE_texdoc")
      expect(stderr).to include(
        ignore_from_file_line "lang=en", texdoc_cnf)
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "with comments" do
    let(:config_content) {
      <<~EOF
        # fuzzy_level = 1
        max_lines = 7  # a trailing comment
      EOF
    }

    before(:each) { File.write(texdoc_cnf, config_content) }
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it "ignores them" do
      expect(stderr).not_to include("fuzzy_level=1")
      expect(stderr).to include(set_from_file_line "max_lines=7", texdoc_cnf)
      expect(stderr).not_to include("syntax error")
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "with a platform-specific file in the same directory" do
    let(:platform) { File.basename(`kpsewhich --var-value SELFAUTOLOC`.chomp) }
    let(:platform_cnf) { ps_texmf_home / "texdoc/texdoc-#{platform}.cnf" }

    before(:each) { File.write(texdoc_cnf, "fuzzy_level = 1\n") }
    before(:each) { File.write(platform_cnf, "fuzzy_level = 2\n") }
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it "is overridden by the platform-specific file" do
      expect(stderr).to include(set_from_file_line "fuzzy_level=2", platform_cnf)
      expect(stderr).to include(ignore_from_file_line "fuzzy_level=1", texdoc_cnf)
      expect(last_command_started).to be_successfully_executed
    end
  end
end
