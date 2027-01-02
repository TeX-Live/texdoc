require 'os'
require 'pathname'
require 'shellwords'
require 'spec_helper'

# The zsh completion function relies on Unix commands
if not OS.windows?
  RSpec.describe "The zsh completion function", :type => :aruba do
    include_context "messages"
    include_context "texmf"

    let(:driver) { Pathname.pwd / "spec/support/zsh_completion.zsh" }
    let(:fpath_dir) { home_dir / "zsh-functions" }

    # the two ways to install the function described in the manual
    let(:setup_fpath) {
      "fpath=(#{fpath_dir} $fpath); autoload -Uz compinit; compinit -u -D"
    }
    let(:setup_eval) {
      "autoload -Uz compinit; compinit -u -D; eval \"$(<#{fpath_dir}/_texdoc)\""
    }

    # zsh must be available on CI
    before(:each) {
      skip "zsh is not available" if not which("zsh") and not ENV["GITHUB_ACTIONS"]
    }

    before(:each) { run_texdoc "--print-completion zsh" }
    before(:each) {
      FileUtils.mkdir_p(fpath_dir)
      File.write(fpath_dir / "_texdoc", stdout)
    }

    # run the driver script; the arguments are quoted for Aruba
    def press_tab setup, input
      args = [setup, input, expected].map { |arg| Shellwords.escape(arg) }
      run_command_and_stop "zsh -f #{driver} #{args.join(" ")}",
        fail_on_error: false
    end

    context "for a long option" do
      let(:expected) { "texdoc --mixed" }

      it "completes the option when installed in fpath" do
        press_tab setup_fpath, "texdoc --mix"
        expect(last_command_started).to be_successfully_executed
      end

      it "completes the option when installed with eval" do
        press_tab setup_eval, "texdoc --mix"
        expect(last_command_started).to be_successfully_executed
      end
    end

    context "for the argument of -d" do
      let(:expected) { "texdoc -d tlpdb" }

      it "completes the debug category" do
        press_tab setup_fpath, "texdoc -d tl"
        expect(last_command_started).to be_successfully_executed
      end
    end

    context "for the argument of -c" do
      let(:expected) { "texdoc -c fuzzy_level" }

      it "completes the configuration item" do
        press_tab setup_fpath, "texdoc -c fuz"
        expect(last_command_started).to be_successfully_executed
      end
    end

    context "for the argument of --print-completion" do
      let(:expected) { "texdoc --print-completion zsh" }

      it "completes the shell name" do
        press_tab setup_fpath, "texdoc --print-completion z"
        expect(last_command_started).to be_successfully_executed
      end
    end

    context "for a package name" do
      let(:expected) { "texdoc texdoc-spec-package" }

      before(:each) {
        FileUtils.mkdir_p(ps_texmf_home / "tlpkg")
        File.write(ps_texmf_home / "tlpkg/texlive.tlpdb", "name texdoc-spec-package\n")
      }

      it "completes the name in texlive.tlpdb" do
        press_tab setup_fpath, "texdoc texdoc-spec-p"
        expect(last_command_started).to be_successfully_executed
      end
    end
  end
end
