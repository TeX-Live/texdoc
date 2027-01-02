require 'spec_helper'
require 'digest/md5'

RSpec.describe "Alias", :type => :aruba do
  include_context "messages"
  include_context "texmf"

  context "defined in texdoc.cnf" do
    let(:config_content) {
      <<~EOF
        alias testalias = texlive
      EOF
    }
    before(:each) { File.write(texdoc_cnf, config_content) }

    let(:test_res_name) { "texlive/texlive-en/texlive-en.pdf" }
    let(:test_res_hash) { Digest::MD5.hexdigest(test_res_name)[0, 7] }
    let(:test_res_realpath) { Regexp.escape(normalize_path(test_res_name)) }

    context "when queried exactly" do
      let(:test_query) { "testalias" }
      before(:each) { run_texdoc "-ddocfile", test_query }

      it "finds the aliased document" do
        expect(stderr).to include(debug_line "search", "Searching documents for pattern \"#{test_query}\"")
        expect(stderr).to match(/#{debug_line "search"} \(#{test_res_hash}\) File \S*#{test_res_realpath} found/)
        expect(stderr).to include(debug_line "docfile", "(#{test_res_hash}) name: #{test_res_name}")
        expect(stderr).to include(debug_line "docfile", "(#{test_res_hash}) matches: texlive (alias)")
        expect(last_command_started).to be_successfully_executed
      end
    end

    context "when queried with a different name" do
      let(:test_query) { "testaliases" }
      before(:each) { run_texdoc "-M", "-ddocfile", test_query }

      it "does not find the aliased document" do
        expect(stderr).to include(debug_line "search", "Searching documents for pattern \"#{test_query}\"")
        expect(stderr).not_to match(/#{debug_line "search"} \(#{test_res_hash}\) File \S*#{test_res_realpath} found/)
        expect(stderr).not_to include(debug_line "docfile", "(#{test_res_hash}) name: #{test_res_name}")
        expect(stderr).not_to include(debug_line "docfile", "(#{test_res_hash}) matches: texlive (alias)")
      end
    end
  end

  context "stopped in texdoc.cnf" do
    before(:each) { File.write(texdoc_cnf, config_content) }

    context "when the keyword has no alias" do
      let(:config_content) {
        <<~EOF
          stopalias babel-code
        EOF
      }

      let(:test_res_name) { "latex/babel/babel-code.pdf" }
      let(:test_res_hash) { Digest::MD5.hexdigest(test_res_name)[0, 7] }
      before(:each) { run_texdoc "-ddocfile", "babel-code" }

      it "still finds the document with the original keyword" do
        expect(stderr).to include(debug_line "docfile", "(#{test_res_hash}) name: #{test_res_name}")
        expect(stderr).to include(debug_line "docfile", "(#{test_res_hash}) matches: babel-code")
        expect(last_command_started).to be_successfully_executed
      end
    end

    context "when an alias is defined after stopalias" do
      let(:config_content) {
        <<~EOF
          stopalias testalias
          alias testalias = texlive
        EOF
      }
      before(:each) { run_texdoc "-M", "-ddocfile", "testalias" }

      it "ignores the alias" do
        expect(stderr).to include(debug_line "search", "Searching documents for pattern \"testalias\"")
        expect(stderr).not_to include("matches: texlive (alias)")
      end
    end
  end

  context "with a score" do
    before(:each) { File.write(texdoc_cnf, "alias(3.3) testalias = babel-code\n") }
    before(:each) { run_texdoc "-dscore", "-lI", "testalias" }

    it "gives the score to the aliased document" do
      expect(stderr).to include(
        debug_line "score", '(4abb904) Matching alias "babel-code", score: 3.3')
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "for a specific language" do
    before(:each) { File.write(texdoc_cnf, "alias testalias-ja = babel-code\n") }

    let(:res_score_line) {
      debug_line "score",
        '(4abb904) Matching alias "babel-code", score: 15.0, (language-based)'
    }

    it "is used when lang matches" do
      run_texdoc "-dscore", "-lI", "-clang=ja", "testalias"

      expect(stderr).to include(res_score_line)
      expect(last_command_started).to be_successfully_executed
    end

    it "is not used when lang does not match" do
      run_texdoc "-dscore", "-lI", "-clang=de", "-c fuzzy_level=0", "testalias"

      expect(stderr).not_to include("Matching alias")
      expect(last_command_started).to have_exit_status(3)
    end
  end
end
