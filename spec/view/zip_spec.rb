require 'spec_helper'
require 'zlib'

# Viewing compressed documents relies on Unix commands and /tmp
if not OS.windows?
  RSpec.describe "Viewing a compressed document", :type => :aruba do
    include_context "messages"
    include_context "texmf"

    let(:sample_gz) { ps_texmf_home / "doc/sample/sample.txt.gz" }
    let(:unzipped_file) {
      Pathname(stderr[/Unzip command: .*>"(.*)"$/, 1])
    }

    before(:each) { set_environment_variable "PAGER_texdoc", "cat" }
    before(:each) { File.write(texdoc_cnf, config_content) }

    context "with zipext_list and the unzip command set" do
      let(:config_content) {
        <<~EOF
          zipext_list = gz
          unzip_gz = gzip -d -c
        EOF
      }

      context "when the file is valid" do
        before(:each) {
          Zlib::GzipWriter.open(sample_gz.to_s) { |gz| gz.write("Hello, zip!\n") }
        }
        before(:each) { run_texdoc "-dview", "--just-view", sample_gz }

        it "views the unzipped file and removes it afterwards" do
          expect(stdout).to include("Hello, zip!")
          expect(stderr).to include(
            debug_line "view", 'Using "viewer_txt" to open the file.')
          expect(unzipped_file.dirname).not_to exist
          expect(last_command_started).to be_successfully_executed
        end
      end

      context "when the file is broken" do
        before(:each) { File.write(sample_gz, "This is not a gzip file.\n") }
        before(:each) { run_texdoc "-dview", "--just-view", sample_gz }

        it "reports the failure and removes the temporary files" do
          expect(stderr).to include(error_line "Failed to unzip #{sample_gz}")
          expect(stderr).not_to include(info_line "View command: ")
          expect(unzipped_file.dirname).not_to exist
          expect(last_command_started).to have_exit_status(1)
        end
      end
    end

    context "without the unzip command" do
      let(:config_content) {
        <<~EOF
          zipext_list = gz
        EOF
      }

      before(:each) { FileUtils.touch(sample_gz) }
      before(:each) { run_texdoc "--just-view", sample_gz }

      it "reports that no unzip command is set" do
        expect(stderr).to include(error_line 'No unzip command for ".gz" files.')
        expect(last_command_started).to have_exit_status(1)
      end
    end
  end
end
