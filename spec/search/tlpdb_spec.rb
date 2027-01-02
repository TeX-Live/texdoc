require 'spec_helper'
require 'digest/md5'
require 'pathname'

RSpec.describe "Document search in tlpdb", :type => :aruba do
  include_context "messages"
  include_context "texmf"

  context "for a runfile, tlp, and docfile name query" do
    let(:test_res_name) { "latex/babel/babel.pdf" }
    let(:test_res_hash) { "b26f92e" }
    let(:test_res_realpath) { normalize_path(texmf_dist / "doc" / test_res_name) }

    let(:test_query) { "babel" }
    before(:each) { run_texdoc "-ddocfile", test_query }

    it "finds the document via both tlpdb and texdocs" do
      expect(stderr).to include(debug_line "search", "Searching documents for pattern \"#{test_query}\"")
      expect(stderr).to include(debug_line "search", "(#{test_res_hash}) File #{test_res_realpath} found")
      expect(stderr).to include(debug_line "docfile", "(#{test_res_hash}) name: #{test_res_name}")
      expect(stderr).to include(debug_line "docfile", "(#{test_res_hash}) matches: #{test_query}")
      expect(stderr).to include(debug_line "docfile", "(#{test_res_hash}) runtodoc: true")
      expect(stderr).to include(debug_line "docfile", "(#{test_res_hash}) tlptodoc: true")
      expect(stderr).to include(debug_line "docfile", "(#{test_res_hash}) sources: tlpdb, texdocs")
    end
  end

  context "for a tlp and docfile name query" do
    let(:test_res_name) { "texmf-dist/doc/man/man1/dvipdfmx.man1.pdf" }
    let(:test_res_hash) { "e49c24d" }
    let(:test_res_realpath) { normalize_path(texmf_dist.parent / test_res_name) }

    let(:test_query) { "dvipdfmx" }
    before(:each) { run_texdoc "-ddocfile", test_query }

    it "finds the document via tlpdb" do
      expect(stderr).to include(debug_line "search", "Searching documents for pattern \"#{test_query}\"")
      expect(stderr).to include(debug_line "search", "(#{test_res_hash}) File #{test_res_realpath} found")
      expect(stderr).to include(debug_line "docfile", "(#{test_res_hash}) name: #{test_res_name}")
      expect(stderr).to include(debug_line "docfile", "(#{test_res_hash}) matches: #{test_query}")
      expect(stderr).not_to include(debug_line "docfile", "(#{test_res_hash}) runtodoc: true")
      expect(stderr).to include(debug_line "docfile", "(#{test_res_hash}) tlptodoc: true")
    end
  end

  context "for a runfile and docfile name query" do
    let(:test_res_name) { "latex/tools/xspace.pdf" }
    let(:test_res_hash) { "9146ab6" }
    let(:test_res_realpath) { normalize_path(texmf_dist / "doc" / test_res_name) }

    let(:test_query) { "xspace" }
    before(:each) { run_texdoc "-ddocfile", test_query }

    it "finds the document via tlpdb" do
      expect(stderr).to include(debug_line "search", "Searching documents for pattern \"#{test_query}\"")
      expect(stderr).to include(debug_line "search", "(#{test_res_hash}) File #{test_res_realpath} found")
      expect(stderr).to include(debug_line "docfile", "(#{test_res_hash}) name: #{test_res_name}")
      expect(stderr).to include(debug_line "docfile", "(#{test_res_hash}) matches: #{test_query}")
      expect(stderr).to include(debug_line "docfile", "(#{test_res_hash}) runtodoc: true")
      expect(stderr).not_to include(debug_line "docfile", "(#{test_res_hash}) tlptodoc: true")
    end
  end

  context "for a docfile listed in tlpdb but missing on the disk" do
    let(:test_tlpdb) { Pathname.pwd / "spec/support/missing_docfile.tlpdb" }
    let(:test_res_name) { "texdoc-spec-missing/missing.pdf" }
    let(:test_res_hash) { Digest::MD5.hexdigest(test_res_name)[0, 7] }
    let(:test_res_realpath) { normalize_path(texmf_dist / "doc" / test_res_name) }

    before(:each) {
      run_texdoc "-I", "-dsearch", "-c texlive_tlpdb=#{test_tlpdb}", "texdoc-spec-missing"
    }

    it "skips the document" do
      expect(stderr).to include(
        debug_line "search",
          "(#{test_res_hash}) File #{test_res_realpath} not found.  Skipping.")
      expect(last_command_started).to have_exit_status(3)
    end
  end

  context "for a tlp name query in a different case" do
    let(:test_res_hash) { "b26f92e" }

    before(:each) { run_texdoc "-ddocfile", "Babel" }

    it "finds the document" do
      expect(stderr).to include(debug_line "docfile", "(#{test_res_hash}) name: latex/babel/babel.pdf")
      expect(stderr).to include(debug_line "docfile", "(#{test_res_hash}) tlptodoc: true")
      expect(last_command_started).to be_successfully_executed
    end
  end

  context "for a runfile with a mixed-case name" do
    let(:test_tlpdb) { Pathname.pwd / "spec/support/mixed_case_runfile.tlpdb" }
    let(:test_res_hash) { "b26f92e" }

    ["MixedCase", "mixedcase"].each do |query|
      context "queried as #{query}" do
        before(:each) {
          run_texdoc "-lI", "-ddocfile", "-c texlive_tlpdb=#{test_tlpdb}", query
        }

        it "finds the document" do
          expect(stderr).to include(debug_line "docfile", "(#{test_res_hash}) runtodoc: true")
          expect(last_command_started).to be_successfully_executed
        end
      end
    end
  end

  context "for the cache of tlpdb" do
    let(:cache_file) { home_dir / "texmf-var/texdoc/cache-tlpdb.lua" }

    before(:each) { run_texdoc "-dtlpdb", "-lI", "texlive-en" }

    it "creates the cache file" do
      expect(stderr).to include(debug_line "tlpdb", "Getting data from tlpdb file")
      expect(stderr).to include(debug_line "tlpdb", "Writing data in cache file")
      expect(cache_file).to exist
    end

    context "in the next run" do
      before(:each) { run_texdoc "-dtlpdb", "-lI", "texlive-en" }

      it "uses the cache file" do
        expect(stderr).to include(debug_line "tlpdb", "Using cached data from")
        expect(stderr).not_to include(debug_line "tlpdb", "Getting data from tlpdb file")
        expect(last_command_started).to be_successfully_executed
      end
    end

    # https://github.com/TeX-Live/texdoc/issues/118
    context "when the cache file is broken" do
      let!(:original_cache) { File.binread(cache_file) }

      {
        "truncated" => ->(data) { data[0, data.size / 2] },
        "empty" => ->(_data) { "" },
      }.each do |state, break_cache|
        context "because it is #{state}" do
          before(:each) { File.binwrite(cache_file, break_cache.call(original_cache)) }
          before(:each) { run_texdoc "-dtlpdb", "-lI", "texlive-en" }

          it "regenerates the cache file and shows the results" do
            expect(stderr).to include(debug_line "tlpdb", "Ignoring broken cache file")
            expect(stderr).to include(debug_line "tlpdb", "Getting data from tlpdb file")
            expect(stdout).to include("texlive-en")
            expect(File.binread(cache_file)).to eq(original_cache)
            expect(last_command_started).to be_successfully_executed
          end
        end
      end
    end

    context "when the cache file cannot be written" do
      # a directory with the same name prevents the file from being created
      before(:each) { cache_file.delete }
      before(:each) { cache_file.mkpath }
      before(:each) { run_texdoc "-lI", "texlive-en" }

      it "gives a warning and shows the results" do
        expect(stderr).to include(warning_line "Failed to create cache file in")
        expect(stdout).to include("texlive-en")
        expect(last_command_started).to be_successfully_executed
      end
    end

    # https://github.com/TeX-Live/texdoc/issues/24
    # https://github.com/TeX-Live/texdoc/issues/68
    it "writes the entries in alphabetical order for reproducibility" do
      tables = File.binread(cache_file).gsub("\r", "").split(/^local /).drop(1)
      expect(tables.size).to eq(3)

      tables.each do |table|
        keys = table.scan(/^  \["(.*)"\] = \{/).flatten
        expect(keys).not_to be_empty
        expect(keys).to eq(keys.sort)
      end
    end
  end
end
