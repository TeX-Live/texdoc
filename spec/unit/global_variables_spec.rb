require 'os'
require 'spec_helper'
require 'pathname'

# Inspect the bytecode to check all functions without executing them.
# The global variables added at load time are checked in texdoclib_test.lua.
#
# The results do not depend on the platform, so skip Windows, where the
# output of texluac does not match the format expected here.
if not OS.windows?
  RSpec.describe "Global variables", :type => :aruba do
    include_context "messages"

    known_globals = [
      # Lua 5.3
      "_G", "_VERSION", "assert", "collectgarbage", "dofile", "error",
      "getmetatable", "ipairs", "load", "loadfile", "next", "pairs", "pcall",
      "print", "rawequal", "rawget", "rawlen", "rawset", "require", "select",
      "setmetatable", "tonumber", "tostring", "type", "xpcall",
      "coroutine", "debug", "io", "math", "os", "package", "string", "table",
      "utf8",
      # texlua
      "arg", "kpse", "status",
      "chgstrcp",  # only on Windows
    ]

    scripts = Pathname.glob(SpecHelpers::Texdoc::TEXDOC_SCRIPT_DIR / "*.tlu").sort

    # texdoclib-const.tlu replaces _ENV to define the constants
    scripts.reject! { |script| script.basename.to_s == "texdoclib-const.tlu" }

    # collect the operands in lines like: 9 [182] SETTABUP 0 -1 3 ; _ENV "num"
    def scan_globals opcode
      stdout.scan(/\[(\d+)\]\s+#{opcode}\s.*; _ENV(?: "(\w+)")?/)
        .map { |line, name| [name, "line #{line}"] }
    end

    scripts.each do |script|
      context "in #{script.basename}" do
        before(:each) { run_command_and_stop "texluac -l -p #{script}" }

        it "are not assigned" do
          # make sure that the bytecode is listed in the expected format
          expect(stdout).to match(/^main </)

          expect(scan_globals "SETTABUP").to be_empty
        end

        it "are not read unless they are known" do
          names = scan_globals "GETTABUP"
          expect(names.map(&:first)).to include("require")

          unknown = names.reject { |name, _| known_globals.include?(name) }
          expect(unknown).to be_empty
        end
      end
    end
  end
end
