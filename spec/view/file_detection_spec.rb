require 'spec_helper'

RSpec.describe "File type", :type => :aruba do
  include_context "messages"
  include_context "texmf"

  context "*.html" do
    before(:each) do
      run_texdoc "-dview --just-view", sample_html
    end

    it "is opened with viewer_html" do
      expect(stderr).to include(
        debug_line "view", 'Using "viewer_html" to open the file.')
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "*.htm" do
    before(:each) do
      run_texdoc "-dview --just-view", sample_htm
    end

    it "is opened with viewer_html" do
      expect(stderr).to include(
        debug_line "view", 'Using "viewer_html" to open the file.')
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "*.dvi" do
    before(:each) do
      run_texdoc "-dview --just-view", sample_dvi
    end

    it "is opened with viewer_dvi" do
      expect(stderr).to include(
        debug_line "view", 'Using "viewer_dvi" to open the file.')
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "*.md" do
    before(:each) do
      run_texdoc "-dview --just-view", sample_md
    end

    it "is opened with viewer_md" do
      expect(stderr).to include(
        debug_line "view", 'Using "viewer_md" to open the file.')
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "*.txt" do
    before(:each) do
      run_texdoc "-dview --just-view", sample_txt
    end

    it "is opened with viewer_txt" do
      expect(stderr).to include(
        debug_line "view", 'Using "viewer_txt" to open the file.')
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "*.pdf" do
    before(:each) do
      run_texdoc "-dview --just-view", sample_pdf
    end

    it "is opened with viewer_pdf" do
      expect(stderr).to include(
        debug_line "view", 'Using "viewer_pdf" to open the file.')
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "*.ps" do
    before(:each) do
      run_texdoc "-dview --just-view", sample_ps
    end

    it "is opened with viewer_ps" do
      expect(stderr).to include(
        debug_line "view", 'Using "viewer_ps" to open the file.')
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "*.tex" do
    before(:each) do
      run_texdoc "-dview --just-view", sample_tex
    end

    it "is opened with viewer_txt as fallback" do
      expect(stderr).to include(
        warning_line 'No viewer defined for ".tex" files, using "viewer_txt" instead.')
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "*.sty" do
    let(:sample_sty) { ps_texmf_home / "doc/sample/sample.sty" }

    before(:each) { FileUtils.touch(sample_sty) }
    before(:each) { run_texdoc "-dview --just-view", sample_sty }

    it "is opened with viewer_txt" do
      expect(stderr).to include(
        debug_line "view", 'Using "viewer_txt" to open the file.')
      expect(stderr).not_to include("No viewer defined")
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "without extension" do
    let(:sample_noext) { ps_texmf_home / "doc/sample/SAMPLE_NOEXT" }

    before(:each) { FileUtils.touch(sample_noext) }
    before(:each) { run_texdoc "-dview --just-view", sample_noext }

    it "is opened with viewer_txt" do
      expect(stderr).to include(
        debug_line "view", 'Using "viewer_txt" to open the file.')
      expect(stderr).not_to include("No viewer defined")
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "of a URL" do
    before(:each) {
      run_texdoc "-dview --just-view", "https://example.com/sample.pdf"
    }

    it "is opened with viewer_html regardless of the extension" do
      expect(stderr).to include(
        debug_line "view", 'Using "viewer_html" to open the file.')
      expect(last_command_started).to be_successfully_executed
    end
  end
end
