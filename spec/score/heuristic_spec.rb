require 'spec_helper'
require 'digest/md5'
require 'pathname'

RSpec.describe "Scoring", :type => :aruba do
  include_context "messages"
  include_context "texmf"

  context 'for the query "babel"' do
    let(:test_query) { "babel" }

    context "babel/babel.pdf" do
      let(:res_score_log) do
        <<~EXPECTED
          texdoc debug-score: (b26f92e) Name used: latex/babel/babel.pdf
          texdoc debug-score: (b26f92e) Start heuristic scoring with pattern: babel
          texdoc debug-score: (b26f92e) New heuristic score: 4.0. Reason: exact match
          texdoc debug-score: (b26f92e) New heuristic score: 5.5. Reason: directory bonus
          texdoc debug-score: (b26f92e) Final heuristic score: 5.5
          texdoc debug-score: (b26f92e) Max pattern score: 5.5
          texdoc debug-score: (b26f92e) Catalogue details bonus: +1.5
          texdoc debug-score: (b26f92e) Final score: 7.0
        EXPECTED
      end

      before(:each) { run_texdoc "-dscore", test_query }

      it "adds the exact match, directory bonus, and catalogue details bonus" do
        expect(stderr).to include(res_score_log)
      end
    end

    context "babel/babel-code.pdf" do
      let(:res_score_log) do
        <<~EXPECTED
          texdoc debug-score: (4abb904) Name used: latex/babel/babel-code.pdf
          texdoc debug-score: (4abb904) Start heuristic scoring with pattern: babel
          texdoc debug-score: (4abb904) New heuristic score: 1.0. Reason: subword match
          texdoc debug-score: (4abb904) New heuristic score: 2.5. Reason: directory bonus
          texdoc debug-score: (4abb904) Final heuristic score: 2.5
          texdoc debug-score: (4abb904) Max pattern score: 2.5
          texdoc debug-score: (4abb904) Catalogue details bonus: +1.5
          texdoc debug-score: (4abb904) Final score: 4.0
        EXPECTED
      end

      before(:each) { run_texdoc "-dscore", test_query }

      it "adds the subword match, directory bonus, and catalogue details bonus" do
        expect(stderr).to include(res_score_log)
      end
    end

    context "babel/README.md" do
      let(:res_score_log) do
        <<~EXPECTED
          texdoc debug-score: (d00421e) Name used: latex/babel/readme.md
          texdoc debug-score: (d00421e) Start heuristic scoring with pattern: babel
          texdoc debug-score: (d00421e) New heuristic score: 1.0. Reason: subword match
          texdoc debug-score: (d00421e) New heuristic score: 0.1. Reason: bad basename
          texdoc debug-score: (d00421e) New heuristic score: 1.6. Reason: directory bonus
          texdoc debug-score: (d00421e) Final heuristic score: 1.6
          texdoc debug-score: (d00421e) Max pattern score: 1.6
          texdoc debug-score: (d00421e) Catalogue "readme" bonus: +0.1
          texdoc debug-score: (d00421e) Adjust by 0.1 from global pattern "readme"
          texdoc debug-score: (d00421e) Final score: 1.8
        EXPECTED
      end

      before(:each) { run_texdoc "-dscore", test_query }

      it "adds the subword match, bad basename, directory bonus, catalogue readme bonus, and adjustment" do
        expect(stderr).to include(res_score_log)
      end
    end
  end

  context 'for the query "texlive"' do
    let(:test_query) { "texlive" }

    context "texlive-en/texlive-en.pdf with lang=de" do
      let(:res_score_log) do
        <<~EXPECTED
          texdoc debug-score: (0da8ec4) Name used: texlive/texlive-en/texlive-en.pdf
          texdoc debug-score: (0da8ec4) Matching alias "texlive-en", score: 10.0
          texdoc debug-score: (0da8ec4) Max pattern score: 10.0
          texdoc debug-score: (0da8ec4) Final score: 10.0
        EXPECTED
      end

      before(:each) { run_texdoc "-dscore", "-clang=de", test_query }

      it "gets the alias match score" do
        expect(stderr).to include(res_score_log)
      end
    end

    context "texlive-en/texlive-en.pdf with lang=en" do
      let(:res_score_log) do
        <<~EXPECTED
          texdoc debug-score: (0da8ec4) Name used: texlive/texlive-en/texlive-en.pdf
          texdoc debug-score: (0da8ec4) Matching alias "texlive-en", score: 15.0, (language-based)
          texdoc debug-score: (0da8ec4) Max pattern score: 15.0
          texdoc debug-score: (0da8ec4) Final score: 15.0
        EXPECTED
      end

      before(:each) { run_texdoc "-dscore", "-clang=en", test_query }

      it "gets the language-based alias match score" do
        expect(stderr).to include(res_score_log)
      end
    end

    context "texlive-en/Makefile" do
      let(:res_score_log) do
        <<~EXPECTED
          texdoc debug-score: (104f55d) Name used: texlive/texlive-en/makefile
          texdoc debug-score: (104f55d) Start heuristic scoring with pattern: texlive
          texdoc debug-score: (104f55d) New heuristic score: 1.0. Reason: subword match
          texdoc debug-score: (104f55d) New heuristic score: 0.1. Reason: bad extension
          texdoc debug-score: (104f55d) New heuristic score: 1.6. Reason: directory bonus
          texdoc debug-score: (104f55d) Final heuristic score: 1.6
          texdoc debug-score: (104f55d) Max pattern score: 1.6
          texdoc debug-score: (104f55d) Adjust by -1000.0 from global pattern "/makefile"
          texdoc debug-score: (104f55d) Final score: -998.4
        EXPECTED
      end

      before(:each) { run_texdoc "-dscore", test_query }

      it "gets a very low score" do
        expect(stderr).to include(res_score_log)
      end
    end
  end

  # https://github.com/TeX-Live/texdoc/issues/102
  # https://github.com/TeX-Live/texdoc/issues/104
  context "for a document and its translation" do
    let(:doc_hash) { Digest::MD5.hexdigest("texdoc-spec/texdoc-spec.pdf")[0, 7] }
    let(:doc_de_hash) { Digest::MD5.hexdigest("texdoc-spec/texdoc-spec-de.pdf")[0, 7] }

    before(:each) {
      FileUtils.mkdir_p(ps_texmf_home / "doc/texdoc-spec")
      FileUtils.touch(ps_texmf_home / "doc/texdoc-spec/texdoc-spec.pdf")
      FileUtils.touch(ps_texmf_home / "doc/texdoc-spec/texdoc-spec-de.pdf")
    }

    # make sure that lang is not set from the environment
    before(:each) {
      ["LANGUAGE", "LC_ALL", "LANG"].each { |var| set_environment_variable var, "C" }
    }

    def result_names
      stdout.scan(/texdoc-spec[^\/\\]*\.pdf/)
    end

    context "without lang" do
      before(:each) { run_texdoc "-dscore", "-lM", "texdoc-spec" }

      it "gives a penalty only to the translation" do
        expect(stderr).to include(debug_line "score", "(#{doc_de_hash}) Locale unmatch: -0.1")
        expect(stderr).not_to include(debug_line "score", "(#{doc_hash}) Locale")
        expect(stderr).not_to include("Locale match bonus")
        expect(result_names).to eq(["texdoc-spec.pdf", "texdoc-spec-de.pdf"])
      end
    end

    context "with lang=de" do
      before(:each) { run_texdoc "-dscore", "-lM", "-clang=de", "texdoc-spec" }

      it "gives a bonus only to the translation" do
        expect(stderr).to include(debug_line "score", "(#{doc_de_hash}) Locale match bonus: +1.0")
        expect(stderr).not_to include(debug_line "score", "(#{doc_hash}) Locale")
        expect(stderr).not_to include("Locale unmatch")
        expect(result_names).to eq(["texdoc-spec-de.pdf", "texdoc-spec.pdf"])
      end
    end
  end

  context "with suffix_list" do
    let(:derived_hash) { Digest::MD5.hexdigest("sample/texdoc-spec-foo.pdf")[0, 7] }
    let(:subword_hash) { Digest::MD5.hexdigest("sample/texdoc-spec-foo-bar.pdf")[0, 7] }

    before(:each) { File.write(texdoc_cnf, "suffix_list = -foo\n") }
    before(:each) {
      FileUtils.touch(ps_texmf_home / "doc/sample/texdoc-spec-foo.pdf")
      FileUtils.touch(ps_texmf_home / "doc/sample/texdoc-spec-foo-bar.pdf")
    }
    before(:each) { run_texdoc "-dscore", "-lI", "texdoc-spec" }

    it "gives higher scores to the matches for derived patterns" do
      expect(stderr).to include(
        debug_line "score",
          "(#{derived_hash}) New heuristic score: 4.5. Reason: exact match for derived pattern: texdoc-spec-foo")
      expect(stderr).to include(
        debug_line "score",
          "(#{subword_hash}) New heuristic score: 3.5. Reason: subword match for derived pattern: texdoc-spec-foo")
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "for documents found only by association in tlpdb" do
    let(:test_tlpdb) { Pathname.pwd / "spec/support/mixed_case_runfile.tlpdb" }

    {
      "texdoc-spec-mixed" => "-1.0 from package name association",
      "mixedcase" => "-5.0 from sty/cls association",
    }.each do |query, reason|
      it "gives #{reason}" do
        run_texdoc "-dscore", "-sI", "-c texlive_tlpdb=#{test_tlpdb}", query

        expect(stderr).to include(debug_line "score", "(b26f92e) New score: #{reason}")
        expect(last_command_started).to be_successfully_executed
      end
    end
  end
end
