require 'spec_helper'
require 'pathname'

# Inspect the bytecode to check all functions without executing them.
# The global variables added at load time are checked in texdoclib_test.lua.
RSpec.describe "Global variables", :type => :aruba do
  include_context "messages"

  scripts = Pathname.glob(SpecHelpers::Texdoc::TEXDOC_SCRIPT_DIR / "*.tlu").sort

  # texdoclib-const.tlu replaces _ENV to define the constants
  scripts.reject! { |script| script.basename.to_s == "texdoclib-const.tlu" }

  scripts.each do |script|
    it "are not assigned in #{script.basename}" do
      run_command_and_stop "texluac -l -p #{script}"

      # make sure that the bytecode is listed in the expected format
      expect(stdout).to match(/^main </)
      expect(stdout).to match(/\sGETTABUP\s.*; _ENV "require"/)

      # lines like: 9 [182] SETTABUP 0 -1 3 ; _ENV "num"
      assignments = stdout.scan(/\[(\d+)\]\s+SETTABUP\s.*; _ENV(.*)$/)
        .map { |line, name| "line #{line}:#{name}" }
      expect(assignments).to be_empty
    end
  end
end
