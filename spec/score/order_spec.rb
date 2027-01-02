require 'spec_helper'

RSpec.describe "Document order in the results", :type => :aruba do
  include_context "messages"
  include_context "texmf"

  context "for documents with different scores" do
    before(:each) { run_texdoc "-lM", "babel" }

    let(:res_list_head) do
      <<~EXPECTED
        babel\t7.0\t#{normalize_path(texmf_dist / "doc/latex/babel/babel.pdf")}\t\tUser guide
        babel\t4.0\t#{normalize_path(texmf_dist / "doc/latex/babel/babel-code.pdf")}\t\tCode documentation
      EXPECTED
    end

    it "sorts them by score" do
      expect(stdout).to start_with(res_list_head)
    end
  end

  context "for documents with the same score and different extensions" do
    before(:each) { run_texdoc "-lM", "texlive-en" }

    let(:res_list_head) do
      <<~EXPECTED
        texlive-en\t10.0\t#{normalize_path(texmf_dist / "doc/texlive/texlive-en/texlive-en.pdf")}\t\t
        texlive-en\t10.0\t#{normalize_path(texmf_dist / "doc/texlive/texlive-en/texlive-en.html")}\t\t
      EXPECTED
    end

    it "sorts them by the position of the extension in ext_list" do
      expect(stdout).to start_with(res_list_head)
    end
  end

  # https://github.com/TeX-Live/texdoc/issues/67
  context "for documents with the same score, extension, and name in different trees" do
    let(:test_doc) { "texdoc-spec/texdoc-spec-dup.pdf" }

    before(:each) {
      ["tree1", "tree2"].each do |tree|
        FileUtils.mkdir_p(home_dir / tree / "texdoc-spec")
        FileUtils.touch(home_dir / tree / test_doc)
      end
    }

    [["tree1", "tree2"], ["tree2", "tree1"]].each do |trees|
      context "when TEXDOCS lists #{trees.join(" before ")}" do
        before(:each) {
          set_environment_variable "TEXDOCS",
            trees.map { |tree| "#{home_dir / tree}//" }.join(",")
        }
        before(:each) { run_texdoc "-lM", "texdoc-spec-dup" }

        it "sorts them by the order of the trees in TEXDOCS" do
          found_trees = stdout.scan(/(tree\d)[\/\\]texdoc-spec[\/\\]/).flatten
          expect(found_trees).to eq(trees)
          expect(last_command_started).to be_successfully_executed
        end
      end
    end
  end
end
