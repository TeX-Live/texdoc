require 'aruba/rspec'
require 'pathname'
require 'fileutils'

module SpecHelpers
  module Texdoc
    # from the repository
    BASE_DIR = Pathname.pwd

    TEXDOC_SCRIPT_DIR = BASE_DIR / "script"
    TEXDOC_TLU = TEXDOC_SCRIPT_DIR / "texdoc.tlu"

    TMP_DIR = BASE_DIR / "tmp"

    REPO_TEXMF_HOME = TMP_DIR / "texmf"
    REPO_TEXMF_DIST = TMP_DIR / "texmf-dist"
    REPO_TEXLIVE_TLPDB = TMP_DIR / "texlive.tlpdb"  # used in shared_context/texmf_context.rb

    # mock
    MOCK_VIEWER = "true"

    # prevent documents from popping up during testing
    def setup_mock_viewers
      set_environment_variable "PAGER_texdoc", MOCK_VIEWER
      set_environment_variable "BROWSER_texdoc", MOCK_VIEWER
      set_environment_variable "DVIVIEWER_texdoc", MOCK_VIEWER
      set_environment_variable "PSVIEWER_texdoc", MOCK_VIEWER
      set_environment_variable "PDFVIEWER_texdoc", MOCK_VIEWER
      set_environment_variable "MDVIEWER_texdoc", MOCK_VIEWER
    end

    # for testing (Aruba creates a unique workspace for each example)
    def home_dir
      Pathname(aruba.home_directory)
    end

    # set up TEXMF trees
    def setup_texmf_trees
      FileUtils.cp_r(REPO_TEXMF_HOME, home_dir)
      FileUtils.cp_r(REPO_TEXMF_DIST, home_dir)

      set_environment_variable "TEXMFHOME", (home_dir / "texmf").to_s
      set_environment_variable "TEXMFVAR", (home_dir / "texmf-var").to_s
      # WARNING: leave TEXMFDIST as is for searching local TeX Live docs
    end

    # run the Texdoc under test
    def run_texdoc *args, interactive: false
      # construct the arguments
      arg_str = ""
      arg_str = " " + args.join(" ") if args.size > 0

      # execute the command
      run_command "texlua #{TEXDOC_TLU}" + arg_str

      # stop the command automatically unless running interactively
      stop_all_commands if !interactive
    end

    # path utility
    def normalize_path path
      pathname = path.to_s

      if OS.windows?
        pathname[0] = pathname[0].downcase
        return pathname.gsub("/", "\\")
      else
        return pathname
      end
    end
  end
end

RSpec.configure do |config|
  config.include SpecHelpers::Texdoc

  config.before(:each) do
    setup_mock_viewers
    setup_texmf_trees
  end
end
