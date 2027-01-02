require 'spec_helper'

RSpec.describe "The view command", :type => :aruba do
  include_context "messages"
  include_context "texmf"

  ["dvi", "html", "md", "pdf", "ps", "txt"].each do |ext|
    let("viewer_#{ext}".to_sym) {
      stderr.match(
        /Setting "viewer_#{ext}=\(?(\S*).*" from built-in defaults/).to_a[1]
    }
  end

  context "when opening a file" do
    before(:each) do
      set_environment_variable "PAGER_texdoc", "echo hello"

      run_texdoc "-dconfig --just-view", sample_txt
    end

    it "runs the viewer" do
      expect(stdout).to include("hello")
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "with %s in the viewer command" do
    before(:each) { set_environment_variable "PAGER_texdoc", "echo before %s after" }
    before(:each) { run_texdoc "-v", "--just-view", sample_txt }

    it "replaces it with the file name" do
      expect(stderr).to match(/View command: echo before ".+sample\.txt" after$/)
      expect(stdout).to match(/before .+sample\.txt"? after/)
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "if the viewer fails to execute" do
    before(:each) do
      set_environment_variable "PAGER_texdoc", "false"

      run_texdoc "-dconfig --just-view", sample_txt
    end

    it "reports the failure" do
      expect(last_command_started).to have_exit_status(1)
      expect(stderr).to include(error_line "Failed to execute: false")
    end
  end

  # The hint is shown only on Unix except macOS
  # https://github.com/TeX-Live/texdoc/issues/59
  if OS.linux?
    context "when DISPLAY is not set" do
      let(:msg_display) {
        error_line "Maybe your viewer failed because DISPLAY is not set."
      }

      before(:each) { delete_environment_variable "DISPLAY" }

      context "if the viewer succeeds" do
        before(:each) { run_texdoc "--just-view", sample_txt }

        it "does not mention DISPLAY" do
          expect(stderr).not_to include(msg_display)
          expect(last_command_started).to be_successfully_executed
        end
      end

      context "if the viewer fails to execute" do
        before(:each) { set_environment_variable "PAGER_texdoc", "false" }
        before(:each) { run_texdoc "--just-view", sample_txt }

        it "mentions DISPLAY as a possible cause" do
          expect(stderr).to include(msg_display)
          expect(last_command_started).to have_exit_status(1)
        end
      end
    end
  end

  context "when no viewer is set for Markdown files" do
    before(:each) do
      delete_environment_variable "MDVIEWER_texdoc"
      set_environment_variable "PAGER_texdoc", "echo hello"

      run_texdoc "-dview --just-view", sample_md
    end

    it "uses the viewer for text files without warning" do
      expect(stdout).to include("hello")
      expect(stderr).to include(
        debug_line "view", 'Using "viewer_md" to open the file.')
      expect(stderr).not_to include("No viewer defined")
      expect(last_command_started).to be_successfully_executed
    end
  end

  if not OS.windows?
    context "when the viewer environment variables are not set" do
      before(:each) do
        delete_environment_variable "PAGER_texdoc"
        delete_environment_variable "BROWSER_texdoc"
        delete_environment_variable "DVIVIEWER_texdoc"
        delete_environment_variable "PSVIEWER_texdoc"
        delete_environment_variable "PDFVIEWER_texdoc"
        delete_environment_variable "MDVIEWER_texdoc"

        run_texdoc "-dconfig --just-view", sample_txt
      end

      it "uses default viewers that exist on the system" do
        expect(which(viewer_dvi)).not_to be_nil
        expect(which(viewer_html)).not_to be_nil
        expect(which(viewer_md)).not_to be_nil
        expect(which(viewer_pdf)).not_to be_nil
        expect(which(viewer_ps)).not_to be_nil
        expect(which(viewer_txt)).not_to be_nil
      end
    end
  end
end
