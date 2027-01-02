# Rakefile for Texdoc.
# Public domain.
require 'rake/clean'
require 'pathname'
require 'optparse'
require 'date'

# basics
PKG_NAME = "texdoc"
PKG_VERSION = "4.1.2"
CTAN_MIRROR = "http://ctan.mirror.rafal.ca/systems/texlive/tlnet"

# working/temporary dirs
BASE_DIR = Pathname.pwd
TMP_DIR = BASE_DIR / "tmp"

# Texdoc files/dirs
TEXDOC_SCRIPT_DIR = BASE_DIR / "script"
TEXDOC_CNF = BASE_DIR / "texdoc.cnf"
TEXDOC_TLU = TEXDOC_SCRIPT_DIR / "texdoc.tlu"

# output dir
OUTPUT_DIR = BASE_DIR / "output"
directory OUTPUT_DIR

# TEXMF
if system("which kpsewhich > #{File::NULL} 2> #{File::NULL}")
  texmf_root = `kpsewhich --var-value TEXMFROOT`.chomp
  texmf_home = `kpsewhich --var-value TEXMFHOME`.chomp
  texmf_var = `kpsewhich --var-value TEXMFVAR`.chomp
else
  # from ENV or dummy
  texmf_root = ENV["TEXMFROOT"] || "texmfroot"
  texmf_home = ENV["TEXMFHOME"] || "texmfhome"
  texmf_var = ENV["TEXMFVAR"] || "texmfvar"
end
TEXMFROOT = Pathname(texmf_root)
TEXMFHOME = Pathname(texmf_home)
TEXMFVAR = Pathname(texmf_var)

TEXMFHOME_SCRIPTS_DIR = TEXMFHOME / "scripts"
TEXMFHOME_TEXDOC_DIR = TEXMFHOME / "texdoc"
directory TEXMFHOME_SCRIPTS_DIR
directory TEXMFHOME_TEXDOC_DIR

# symlinks
TEXDOC_LINK = TEXMFHOME_SCRIPTS_DIR / "texdoc"
TEXDOC_CNF_LINK = TEXMFHOME_TEXDOC_DIR / "texdoc-dist.cnf"

# pseudo TEXMF
PS_TEXMF = TMP_DIR / "texmf"
PS_TEXMF_SCRIPTS_DIR = PS_TEXMF / "scripts"
PS_TEXMF_TEXDOC_DIR = PS_TEXMF / "texdoc"
directory PS_TEXMF_SCRIPTS_DIR
directory PS_TEXMF_TEXDOC_DIR

PS_TEXDOC_LINK = PS_TEXMF_SCRIPTS_DIR / "texdoc"
PS_TEXDOC_CNF_LINK = PS_TEXMF_TEXDOC_DIR / "texdoc-dist.cnf"
file PS_TEXDOC_LINK => PS_TEXMF_SCRIPTS_DIR do
  ln_s TEXDOC_SCRIPT_DIR, PS_TEXDOC_LINK
end
file PS_TEXDOC_CNF_LINK => PS_TEXMF_TEXDOC_DIR do
  ln_s TEXDOC_CNF, PS_TEXDOC_CNF_LINK
end

# link to texlive.tlpdb
PS_TEXLIVE_TLPDB = TMP_DIR / "texlive.tlpdb"
file PS_TEXLIVE_TLPDB do
  ln_s TEXMFROOT / "tlpkg/texlive.tlpdb", PS_TEXLIVE_TLPDB
end

# sample files
SAMPLE_DOC_DIR = PS_TEXMF / "doc/sample"
directory SAMPLE_DOC_DIR

SAMPLE_FILES = []
["html", "htm", "dvi", "md", "txt", "pdf", "ps", "tex"].each do |ext|
  sample_file = SAMPLE_DOC_DIR / "sample.#{ext}"
  file sample_file => SAMPLE_DOC_DIR do
    touch sample_file
  end
  SAMPLE_FILES << sample_file
end

# dummy texdoc.cnf
PS_TEXMFDIST = TMP_DIR / "texmf-dist"
PS_TEXMFDIST_TEXDOC_DIR = PS_TEXMFDIST / "texdoc"
directory PS_TEXMFDIST_TEXDOC_DIR

DUMMY_TEXDOC_CNFS = []
[PS_TEXMF_TEXDOC_DIR, PS_TEXMFDIST_TEXDOC_DIR].each do |texmf|
  texdoc_cnf = texmf / "texdoc.cnf"
  file texdoc_cnf => texmf do touch texdoc_cnf end
  DUMMY_TEXDOC_CNFS << texdoc_cnf
end

# options for ronn
RONN_OPTS = [
  "--manual=\"Texdoc manual\"",
  "--organization=\"Texdoc #{PKG_VERSION}\"",
  "--date=\"#{Time.now.strftime('%F')}\""
].join(" ")

# cleaning
CLEAN.include(["doc/*", "tmp"])
CLEAN.exclude(["doc/*.md", "doc/*.cls", "doc/*.tex", "doc/*.pdf", "doc/*.1"])
CLOBBER.include(["doc/*.pdf", "doc/*.1", "script/*.lua", "*.zip"])

desc "Install Texdoc to your system"
task :install => [TEXMFHOME_SCRIPTS_DIR, TEXMFHOME_TEXDOC_DIR] do
  # check the existence of the texdoc source
  fail "Directory #{TEXDOC_SCRIPT_DIR} does not exists" if !TEXDOC_SCRIPT_DIR.directory?
  fail "File #{TEXDOC_CNF} does not exists" if !TEXDOC_CNF.file?
  fail "File #{TEXDOC_TLU} does not exists" if !TEXDOC_TLU.file?

  # create the symbolic links
  fail "Local Texdoc is already installed" if TEXDOC_LINK.file? or TEXDOC_CNF_LINK.file?
  ln_s TEXDOC_SCRIPT_DIR, TEXDOC_LINK
  ln_s TEXDOC_CNF, TEXDOC_CNF_LINK
end

desc "Uninstall Texdoc from your system"
task :uninstall do
  # check the symlinks
  fail "#{TEXDOC_LINK} is not a symbolic link" if !TEXDOC_LINK.symlink?
  fail "#{TEXDOC_CNF_LINK} is not a symbolic link" if !TEXDOC_CNF_LINK.symlink?

  # check this Texdoc is installed to the system
  if TEXDOC_LINK.readlink != TEXDOC_SCRIPT_DIR or TEXDOC_CNF_LINK.readlink != TEXDOC_CNF
    fail("Another texdoc is installed; stop uninstalling")
  end

  # execute unlink
  safe_unlink [TEXDOC_LINK, TEXDOC_CNF_LINK]
end

desc "Run tests [options available]"
task :test =>
    [PS_TEXDOC_LINK, PS_TEXDOC_CNF_LINK, PS_TEXLIVE_TLPDB] +
    SAMPLE_FILES + DUMMY_TEXDOC_CNFS do
  # parse options
  options = {}
  if ARGV.delete("--")
    OptionParser.new do |opts|
      opts.banner = "Usage: rake test [-- OPTION...]"
      opts.on("-o", "--opts=OPTS", "Pass OPTS to RSpec") do |args|
        options[:args] = args
      end
      opts.on("-l", "--list=LIST", "Load only specified specs in LIST") do |args|
        options[:list] = args
      end
    end.parse!(ARGV)
  end

  # use controlled environment
  if not ENV["GITHUB_ACTIONS"]
    env_path = ENV["PATH"]
    ENV.clear
    ENV["PATH"] = env_path
  end
  ENV["TEXMFHOME"] = PS_TEXMF.to_s

  # check version
  sh "texlua #{TEXDOC_TLU} -f"

  # construct options
  opt_args = if options[:args]
    " " + options[:args].strip
  else
    ""
  end
  opt_files = if options[:list]
    " " + options[:list].split(",").map{|i|"spec/#{i.strip}_spec.rb"}.join(" ")
  else
    ""
  end

  # run rspec
  sh "bundle exec rspec" + opt_args + opt_files

  # make sure to end this process
  exit 0
end

desc "Run Texdoc without installing [options available]"
task :run_texdoc => [PS_TEXDOC_LINK, PS_TEXDOC_CNF_LINK] do
  # parse options
  options = {}
  if ARGV.delete("--")
    OptionParser.new do |opts|
      opts.banner = "Usage: rake run_texdoc [-- OPTION...]"
      opts.on("-a", "--args=ARGS", "Pass ARGS to Texdoc") do |args|
        options[:args] = args
      end
    end.parse!(ARGV)
  end

  # use controlled environment
  ENV["TEXMFHOME"] = PS_TEXMF.to_s

  # run texdoc
  sh "texlua #{TEXDOC_TLU} #{options[:args]}"

  # make sure to end this process
  exit 0
end

desc "Generate a pre-hashed cache file [options available]"
task :gen_datafile => [PS_TEXDOC_LINK, PS_TEXDOC_CNF_LINK] do
  # parse options
  options = {}
  if ARGV.delete("--")
    OptionParser.new do |opts|
      opts.banner = "Usage: rake gen_datafile [-- OPTION...]"
      opts.on("--tlpdb=PATH", "Use texlive.tlpdb at PATH") do |args|
        options[:tlpdb] = args
      end
    end.parse!(ARGV)
  end

  # use controlled environment
  ENV["TEXMFHOME"] = PS_TEXMF.to_s

  # determine command line option for texdoc
  if options[:tlpdb]
    clo = "-c 'texlive_tlpdb=#{options[:tlpdb]}' -lM"
  else
    clo = "-lM"
  end

  # run Texdoc to generate a flesh cache file
  sh "texlua #{TEXDOC_TLU} #{clo} texlive-en > #{File::NULL}"

  # copy the cache file
  cp TEXMFVAR / "texdoc/cache-tlpdb.lua", TEXDOC_SCRIPT_DIR / "Data.tlpdb.lua"

  # make sure to end this process
  exit 0
end

desc "Compare the best search results with another version [options available]"
task :compare_results => OUTPUT_DIR do
  # parse options
  options = {}
  if ARGV.delete("--")
    OptionParser.new do |opts|
      opts.banner = "Usage: rake compare_results [-- OPTION...]"
      opts.on("-b", "--base=REV", "Compare with REV (default: the latest tag)") do |arg|
        options[:base] = arg
      end
      opts.on("-q", "--queries=LIST", Array,
        "Search only for comma-separated queries in LIST") do |arg|
        options[:queries] = arg
      end
    end.parse!(ARGV)
  end

  base = options[:base] || `git describe --tags --abbrev=0`.chomp
  fail "No tag found; specify a revision with --base" if base.empty?

  # extract the base version; start from scratch not to reuse any cache files
  work_dir = TMP_DIR / "compare_results"
  base_dir = work_dir / "base"
  rm_rf work_dir, verbose: false
  mkdir_p base_dir, verbose: false
  sh "git archive -o '#{work_dir}/base.tar' '#{base}' script texdoc.cnf"
  sh "tar -xf '#{work_dir}/base.tar' -C '#{base_dir}'"
  sources = { "old" => base_dir, "new" => BASE_DIR }

  # collect queries: names of packages, .sty and .cls files, and aliases
  queries = options[:queries]
  if not queries
    queries = []
    in_runfiles = false
    File.foreach(TEXMFROOT / "tlpkg/texlive.tlpdb", encoding: "UTF-8") do |line|
      in_runfiles = line.start_with?("runfiles ") if not line.start_with?(" ")
      if line =~ /^name ([^.\s]+)$/
        queries << $1
      elsif in_runfiles && line =~ /\/([^\/\s]+)\.(?:sty|cls)\s/
        queries << $1
      end
    end
    sources.each_value do |dir|
      File.foreach(dir / "texdoc.cnf", encoding: "UTF-8") do |line|
        queries << $1 if line =~ /^alias(?:\(.*?\))?\s+(\S+)\s*=/
      end
    end
    queries = queries.uniq.sort
  end
  query_file = work_dir / "queries.txt"
  File.write(query_file, queries.join("\n") + "\n")

  # search with both versions in parallel
  puts "Comparing the working tree with #{base} (#{queries.size} queries)..."
  procs = sources.map do |name, dir|
    texmf = work_dir / name / "texmf"
    mkdir_p [texmf / "scripts", texmf / "texdoc"], verbose: false
    ln_s dir / "script", texmf / "scripts/texdoc", verbose: false
    ln_s dir / "texdoc.cnf", texmf / "texdoc/texdoc-dist.cnf", verbose: false

    # use controlled environment; the cache files must not be shared because
    # the format may be different
    env = {
      "TEXMFHOME" => texmf.to_s,
      "TEXMFCONFIG" => (work_dir / name / "texmf-config").to_s,
      "TEXMFVAR" => (work_dir / name / "texmf-var").to_s,
    }
    result_file = work_dir / "#{name}.tsv"
    pid = spawn(env, "texlua", (BASE_DIR / "tools/best_results.lua").to_s,
      query_file.to_s, result_file.to_s)
    [name, pid, result_file]
  end
  failed = procs.reject { |_, pid, _| Process.wait2(pid)[1].success? }
  fail "Failed to get the #{failed.map(&:first).join(" and ")} results" if failed.any?

  # show only the queries whose best results are different
  old, new = procs.map do |_, _, file|
    File.readlines(file, chomp: true, encoding: "UTF-8").to_h do |line|
      query, score, name = line.split("\t")
      [query, { score: score, name: name }]
    end
  end
  changed = queries.select { |q| old[q][:name] != new[q][:name] }

  report = ["Best results: #{base} (-) vs. the working tree (+)", ""]
  changed.each do |q|
    report << q
    [["-", old[q]], ["+", new[q]]].each do |sign, res|
      report << "  #{sign} #{res[:name] ? "%6s  %s" % res.values : "(no results)"}"
    end
  end
  report << "" if changed.any?
  report << "#{changed.size} of #{queries.size} queries changed."
  puts report

  output_file = OUTPUT_DIR / DateTime.now.strftime('%Y%m%d-%H%M%S.txt')
  File.write(output_file, report.join("\n") + "\n")
  puts "Saved to #{output_file}"

  # make sure to end this process
  exit 0
end

desc "Check aliases are alive"
task :check_aliases  => [PS_TEXDOC_LINK, PS_TEXDOC_CNF_LINK] do
  # collect aliases
  aliases = []
  File.open(TEXDOC_CNF) do |file|
    file.each_line do |line|
      m = line.match(/^alias(\(.*?\)|)\s*(\S*)\s*=\s*(\S*)\s*$/)
      if m
        aliases.push(m[2..3])
      end
    end
  end

  # execute the check
  nof_ineffective = 0
  aliases.each do |al|
    stderr = `texlua #{TEXDOC_TLU} -dscore -lM '#{al[0]}' 3>&2 2>&1 1>#{File::NULL}`
    if stderr.include?("Matching alias \"#{al[1]}\"")
      puts "#{al[0]} -> #{al[1]} ... OK"
    else
      puts "#{al[0]} -> #{al[1]} ... ineffective"
      nof_ineffective += 1
    end
  end

  # finale
  if nof_ineffective == 0
    msg = "All is OK."
  else
    msg = "#{nof_ineffective} aliases are ineffective."
  end

  puts "\n#{aliases.size} aliases found. #{msg}"
end

desc "Generate all documentation"
task :doc do
  cd "doc"
  sh "llmk -qs texdoc.tex"
  sh "bundle exec ronn -r #{RONN_OPTS} texdoc.1.md 2> #{File::NULL}"
end

desc "Preview the manpage"
task :man do
  cd "doc"
  sh "bundle exec ronn -m #{RONN_OPTS} texdoc.1.md"
end

desc "Bump version"
task :bump_version do
  if ARGV.delete("--")
    new_version = ARGV[1].gsub(".", "\\.")
  end
  fail "New version must be specified" if new_version == nil

  old_version = PKG_VERSION.gsub(".", "\\.")
  this_year = Date.today.year.to_s
  release_date = Date.today.strftime('%Y-%m-%d')

  # version
  [
    "./spec/support/shared_contexts/version_context.rb",
    "./script/texdoclib-const.tlu",
    "./doc/texdoc.tex",
    "./Rakefile"
  ].each do |file|
    sh "sed -i '' 's/#{old_version}/#{new_version}/' #{file}"
  end

  # copyright year
  [
    "./spec/action/version_spec.rb",
    "./script/texdoclib-const.tlu",
    "./script/texdoclib.tlu",
    "./doc/texdoc.1.md",
    "./doc/texdoc.tex",
    "./doc/texdoc-doc.cls",
    "./README.md"
  ].each do |file|
    sh "sed -i '' -E 's/-20[0-9][0-9]/-#{this_year}/' #{file}"
  end

  # release date
  [
    "./spec/support/shared_contexts/version_context.rb",
    "./script/texdoclib-const.tlu"
  ].each do |file|
    sh "sed -i '' -E 's/20[0-9][0-9]-[0-9][0-9]-[0-9][0-9]/#{release_date}/' #{file}"
  end

  exit 0
end

desc "Create an archive for CTAN"
task :ctan => :doc do
  # initialize the target
  TARGET_DIR = TMP_DIR / PKG_NAME
  TARGET_SCRIPT_DIR, TARGET_DOC_DIR = TARGET_DIR / "script", TARGET_DIR / "doc"
  rm_rf TARGET_DIR
  mkdir_p [TARGET_SCRIPT_DIR, TARGET_DOC_DIR]

  # copy all required files
  cd BASE_DIR
  cp ["COPYING", "README.md", "NEWS", "texdoc.cnf"], TARGET_DIR
  cp Dir.glob("script/*.tlu"), TARGET_SCRIPT_DIR

  docs = ["texdoc-doc.cls", "texdoc.tex", "texdoc.pdf", "texdoc.1"]
  docs.each do |name|
    cp "doc/#{name}", TARGET_DOC_DIR
  end

  # create zip archive
  ZIP_NAME = "#{PKG_NAME}-#{PKG_VERSION}.zip"
  cd TMP_DIR
  sh "zip -q -r #{ZIP_NAME} #{PKG_NAME}"
  mv "#{ZIP_NAME}", BASE_DIR
end

desc "Setup TeX Live on Unix-like pratforms"
task :setup_unix do
  # only for GitHub Actions
  fail "This task only works on GitHub Actions" if not ENV["GITHUB_ACTIONS"]

  # prepare the install dir
  INSTALL_DIR = TMP_DIR + Time.now.strftime("%F")
  mkdir_p INSTALL_DIR
  cd INSTALL_DIR

  # download install-tl
  sh "wget #{CTAN_MIRROR}/install-tl-unx.tar.gz"
  sh "tar zxvf install-tl-unx.tar.gz"
  cd Dir.glob("install-tl-20[0-9][0-9]*")[0]

  # config
  profile = <<~EOF
    selected_scheme scheme-small
    TEXDIR /tmp/texlive
    TEXMFCONFIG ~/.texlive/texmf-config
    TEXMFHOME ~/texmf
    TEXMFLOCAL /tmp/texlive/texmf-local
    TEXMFSYSCONFIG /tmp/texlive/texmf-config
    TEXMFSYSVAR /tmp/texlive/texmf-var
    TEXMFVAR ~/.texlive/texmf-var
    tlpdbopt_install_srcfiles 0
  EOF

  File.open("texdoc.profile", "w") {|f| f.puts(profile)}

  # run install script
  sh "./install-tl -profile ./texdoc.profile -repository #{CTAN_MIRROR}"
  sh "tlmgr init-usertree"

  # finish
  cd BASE_DIR
  rm_rf INSTALL_DIR
end

desc "Setup TeX Live on Windows"
task :setup_windows do
  # only for GitHub Actions
  fail "This task only works on GitHub Actions" if not ENV["GITHUB_ACTIONS"]

  # prepare the install dir
  INSTALL_DIR = TMP_DIR + Time.now.strftime("%F")
  mkdir_p INSTALL_DIR
  cd INSTALL_DIR

  # download install-tl
  sh "curl -O #{CTAN_MIRROR}/install-tl.zip"
  sh "unzip install-tl.zip"
  cd Dir.glob("install-tl-20[0-9][0-9]*")[0]

  # config
  profile = <<~EOF
    selected_scheme scheme-small
    TEXDIR D:/texlive
    TEXMFCONFIG ~/.texlive/texmf-config
    TEXMFHOME ~/texmf
    TEXMFLOCAL D:/texlive/texmf-local
    TEXMFSYSCONFIG D:/texlive/texmf-config
    TEXMFSYSVAR D:/texlive/texmf-var
    TEXMFVAR ~/.texlive/texmf-var
    binary_windows 1
    tlpdbopt_install_srcfiles 0
  EOF

  File.open("texdoc.profile", "w") {|f| f.puts(profile)}

  # run install script
  opt_profile = "-profile ./texdoc.profile"
  opt_repo = "-repository #{CTAN_MIRROR}"
  sh "echo y | install-tl-windows.bat #{opt_profile} #{opt_repo}"
  sh "tlmgr.bat init-usertree"

  # finish
  cd BASE_DIR
  rm_rf INSTALL_DIR
end
