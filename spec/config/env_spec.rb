require 'spec_helper'

RSpec.describe "Environment variables", :type => :aruba do
  include_context "messages"

  let(:mock_viewer) { SpecHelpers::Texdoc::MOCK_VIEWER }

  context "BROWSER" do
    before(:each) { delete_environment_variable "BROWSER_texdoc" }
    before(:each) { set_environment_variable "BROWSER", mock_viewer }
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it "sets the config item" do
      expect(stderr).to include(set_from_env_line "viewer_html=#{mock_viewer}", "BROWSER")
    end
  end

  context "BROWSER_texdoc" do
    before(:each) { set_environment_variable "BROWSER", mock_viewer }
    before(:each) { set_environment_variable "BROWSER_texdoc", mock_viewer }
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it "takes priority over BROWSER" do
      expect(stderr).to include(set_from_env_line "viewer_html=#{mock_viewer}", "BROWSER_texdoc")
      expect(stderr).to include(ignore_from_env_line "viewer_html=#{mock_viewer}", "BROWSER")
    end
  end

  # check that Texdoc works when an environment variable contains a colon or semicolon
  # https://github.com/TeX-Live/texdoc/issues/48
  context "with a colon- or semicolon-separated list in BROWSER_texdoc" do
    if OS.windows?
      before(:each) {
        set_environment_variable "BROWSER_texdoc", "#{mock_viewer};should-be-truncated"
      }
    else
      before(:each) {
        set_environment_variable "BROWSER_texdoc", "#{mock_viewer}:should-be-truncated"
      }
    end
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it "uses the first element" do
      expect(stderr).to include(set_from_env_line "viewer_html=#{mock_viewer}", "BROWSER_texdoc")
    end
  end

  context "DVIVIEWER" do
    before(:each) { delete_environment_variable "DVIVIEWER_texdoc" }
    before(:each) { set_environment_variable "DVIVIEWER", mock_viewer }
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it "sets the config item" do
      expect(stderr).to include(set_from_env_line "viewer_dvi=#{mock_viewer}", "DVIVIEWER")
    end
  end

  context "DVIVIEWER_texdoc" do
    before(:each) { set_environment_variable "DVIVIEWER", mock_viewer }
    before(:each) { set_environment_variable "DVIVIEWER_texdoc", mock_viewer }
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it "takes priority over DVIVIEWER" do
      expect(stderr).to include(set_from_env_line "viewer_dvi=#{mock_viewer}", "DVIVIEWER_texdoc")
      expect(stderr).to include(ignore_from_env_line "viewer_dvi=#{mock_viewer}", "DVIVIEWER")
    end
  end

  context "MDVIEWER" do
    before(:each) { delete_environment_variable "MDVIEWER_texdoc" }
    before(:each) { set_environment_variable "MDVIEWER", mock_viewer }
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it "sets the config item" do
      expect(stderr).to include(set_from_env_line "viewer_md=#{mock_viewer}", "MDVIEWER")
    end
  end

  context "MDVIEWER_texdoc" do
    before(:each) { set_environment_variable "MDVIEWER", mock_viewer }
    before(:each) { set_environment_variable "MDVIEWER_texdoc", mock_viewer }
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it "takes priority over MDVIEWER" do
      expect(stderr).to include(set_from_env_line "viewer_md=#{mock_viewer}", "MDVIEWER_texdoc")
      expect(stderr).to include(ignore_from_env_line "viewer_md=#{mock_viewer}", "MDVIEWER")
    end
  end

  context "PAGER" do
    before(:each) { delete_environment_variable "PAGER_texdoc" }
    before(:each) { set_environment_variable "PAGER", mock_viewer }
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it "sets the config item" do
      expect(stderr).to include(set_from_env_line "viewer_txt=#{mock_viewer}", "PAGER")
    end
  end

  context "PAGER_texdoc" do
    before(:each) { set_environment_variable "PAGER", mock_viewer }
    before(:each) { set_environment_variable "PAGER_texdoc", mock_viewer }
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it "takes priority over PAGER" do
      expect(stderr).to include(set_from_env_line "viewer_txt=#{mock_viewer}", "PAGER_texdoc")
      expect(stderr).to include(ignore_from_env_line "viewer_txt=#{mock_viewer}", "PAGER")
    end
  end

  context "PDFVIEWER" do
    before(:each) { delete_environment_variable "PDFVIEWER_texdoc" }
    before(:each) { set_environment_variable "PDFVIEWER", mock_viewer }
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it "sets the config item" do
      expect(stderr).to include(set_from_env_line "viewer_pdf=#{mock_viewer}", "PDFVIEWER")
    end
  end

  context "PDFVIEWER_texdoc" do
    before(:each) { set_environment_variable "PDFVIEWER", mock_viewer }
    before(:each) { set_environment_variable "PDFVIEWER_texdoc", mock_viewer }
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it "takes priority over PDFVIEWER" do
      expect(stderr).to include(set_from_env_line "viewer_pdf=#{mock_viewer}", "PDFVIEWER_texdoc")
      expect(stderr).to include(ignore_from_env_line "viewer_pdf=#{mock_viewer}", "PDFVIEWER")
    end
  end

  context "PSVIEWER" do
    before(:each) { delete_environment_variable "PSVIEWER_texdoc" }
    before(:each) { set_environment_variable "PSVIEWER", mock_viewer }
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it "sets the config item" do
      expect(stderr).to include(set_from_env_line "viewer_ps=#{mock_viewer}", "PSVIEWER")
    end
  end

  context "PSVIEWER_texdoc" do
    before(:each) { set_environment_variable "PSVIEWER", mock_viewer }
    before(:each) { set_environment_variable "PSVIEWER_texdoc", mock_viewer }
    before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

    it "takes priority over PSVIEWER" do
      expect(stderr).to include(set_from_env_line "viewer_ps=#{mock_viewer}", "PSVIEWER_texdoc")
      expect(stderr).to include(ignore_from_env_line "viewer_ps=#{mock_viewer}", "PSVIEWER")
    end
  end

  context "LANGUAGE_texdoc" do
    before(:each) { set_environment_variable "LANGUAGE_texdoc", "ja" }
    before(:each) { set_environment_variable "LANGUAGE", "en" }
    before(:each) { set_environment_variable "LC_ALL", "en" }
    before(:each) { set_environment_variable "LANG", "en" }
    before(:each) { run_texdoc "-dconfig", "texlive-en" }

    it "takes priority over LANGUAGE, LC_ALL, and LANG" do
      expect(stderr).to include(set_from_env_line "lang=ja", "LANGUAGE_texdoc")
      expect(stderr).to include(ignore_from_env_line "lang=en", "LANGUAGE")
      expect(stderr).to include(ignore_from_env_line "lang=en", "LC_ALL")
      expect(stderr).to include(ignore_from_env_line "lang=en", "LANG")
    end
  end

  context "LANGUAGE" do
    before(:each) { set_environment_variable "LANGUAGE", "fr" }
    before(:each) { set_environment_variable "LC_ALL", "en" }
    before(:each) { set_environment_variable "LANG", "en" }
    before(:each) { run_texdoc "-dconfig", "texlive-en" }

    it "takes priority over LC_ALL and LANG" do
      expect(stderr).to include(set_from_env_line "lang=fr", "LANGUAGE")
      expect(stderr).to include(ignore_from_env_line "lang=en", "LC_ALL")
      expect(stderr).to include(ignore_from_env_line "lang=en", "LANG")
    end
  end

  context "LC_ALL" do
    before(:each) { set_environment_variable "LC_ALL", "ja_JP.UTF-8" }
    before(:each) { run_texdoc "-dconfig", "texlive-en" }

    it "sets the config item" do
      expect(stderr).to include(set_from_env_line "lang=ja", "LC_ALL")
    end
  end

  context "LANG" do
    before(:each) { set_environment_variable "LC_ALL", "Japanese_Japan.932" }
    before(:each) { set_environment_variable "LANG", "en_US.UTF-8" }
    before(:each) { run_texdoc "-dconfig", "texlive-en" }

    it "is used when LC_ALL is not a parsable locale" do
      expect(stderr).to include(set_from_env_line "lang=en", "LANG")
    end
  end

  # deprecated variables
  ["TEXDOCVIEW_pdf", "TEXDOC_VIEWER_PDF"].each do |var|
    context var do
      before(:each) { delete_environment_variable "PDFVIEWER_texdoc" }
      before(:each) { set_environment_variable var, mock_viewer }
      before(:each) { run_texdoc "-dconfig", "-lI", "texlive-en" }

      it "still sets the config item" do
        expect(stderr).to include(set_from_env_line "viewer_pdf=#{mock_viewer}", var)
      end
    end
  end
end
