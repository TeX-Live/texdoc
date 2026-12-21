require 'spec_helper'

RSpec.describe 'The "files" action', :type => :aruba do
  include_context "version"
  include_context "messages"
  include_context "texmf"

  context "when executed" do
    context "with --files" do
      before(:each) { run_texdoc "--files" }

      it { expect(last_command_started).to be_successfully_executed }
    end

    context "with -f" do
      before(:each) { run_texdoc "-f" }

      it { expect(last_command_started).to be_successfully_executed }
    end

    context "with -f -l" do
      before(:each) { run_texdoc "-f -l" }

      it { expect(last_command_started).to be_successfully_executed }
    end
  end

  context "output" do
    # known files
    let(:texdoclib) { ps_texmf_home / "scripts/texdoc/texdoclib.tlu" }

    let(:dist_texdoc_dist_cnf) { ps_texmf_dist / "texdoc/texdoc-dist.cnf" }
    let(:dist_texdoc_cnf) { ps_texmf_dist / "texdoc/texdoc.cnf" }

    let(:home_texdoc_dist_cnf) { ps_texmf_home / "texdoc/texdoc-dist.cnf" }
    let(:home_texdoc_cnf) { ps_texmf_home / "texdoc/texdoc.cnf" }

    # message
    let(:version_info) { "#{normalize_path(texdoclib)} #{version}" }
    let(:configuration_files) { "Configuration file(s):" }
    let(:recommended_files) do
      <<~EXPECTED
        Recommended file(s) for personal settings:
            #{normalize_path(home_texdoc_cnf)}
      EXPECTED
    end

    # generating config file line
    def file_line status, file
      return "    #{status}\t#{normalize_path(file)}"
    end

    context "with -f" do
      before(:each) { set_environment_variable "TEXMFDIST", ps_texmf_dist.to_s }
      before(:each) { run_texdoc "-f" }

      it "includes the version information" do
        expect(stdout).to include(version_info)
      end

      it "lists the active config files" do
        expect(stdout).to include(configuration_files)
        expect(stdout).to include(file_line "active", home_texdoc_cnf)
        expect(stdout).to include(file_line "active", home_texdoc_dist_cnf)
      end

      it "lists the disabled config files" do
        expect(stdout).to include(file_line "disabled", dist_texdoc_cnf)
      end

      it "does not list missing config files" do
        expect(stdout).not_to include(file_line "not found", dist_texdoc_dist_cnf)
      end

      it "shows the recommended file for personal settings" do
        expect(stdout).to include(recommended_files)
      end
    end

    context "with -vf" do
      before(:each) { set_environment_variable "TEXMFDIST", ps_texmf_dist.to_s }
      before(:each) { run_texdoc "-vf" }

      it "includes the version information" do
        expect(stdout).to include(version_info)
      end

      it "lists the active config files" do
        expect(stdout).to include(configuration_files)
        expect(stdout).to include(file_line "active", home_texdoc_cnf)
        expect(stdout).to include(file_line "active", home_texdoc_dist_cnf)
      end

      it "lists the disabled config files" do
        expect(stdout).to include(file_line "disabled", dist_texdoc_cnf)
      end

      it "lists missing config files" do
        expect(stdout).to include(file_line "not found", dist_texdoc_dist_cnf)
      end

      it "shows the recommended file for personal settings" do
        expect(stdout).to include(recommended_files)
      end
    end
  end
end
