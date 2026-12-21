# Test scripts for Texdoc

We use [RSpec](http://rspec.info/documentation/) + [Aruba](https://github.com/cucumber/aruba) for testing Texdoc.

Files under this directory are public domain.

## How the Texdoc tests work

The Texdoc tests are a bit complicated because they need to work together with the TEXMF trees of TeX Live. Here is an overview of how they work.

Running the Texdoc tests requires a local installation of TeX Live whose binaries are in PATH. The `texmf-dist` tree of this installation is used as TEXMFDIST during the test run, except in a few cases.

TEXMFHOME, on the other hand, is generated dynamically. Therefore, you should not run `rspec` directly; always use the `rake test` command instead. This rake task automatically generates the TEXMF trees used in the tests in a temporary directory (`tmp/`).

Aruba runs each example in its own working directory `tmp/aruba-*` with a unique name. This directory is also used as HOME and is removed after the example succeeds. Before each example, the TEXMFHOME tree generated above is copied into this directory (see [`support/helpers/texdoc.rb`](./support/helpers/texdoc.rb)), and the environment variable TEXMFHOME is set to point to the copy. Thus, the Texdoc under test uses this tree.

## Tips for spec writers

The `-l` option saves time by limiting the spec files to run. Specify them as a comma-separated list of paths relative to `spec/`, without the `_spec.rb` suffix (e.g., `-l mode/list,score/adjscore`).

The `-o` option passes command-line options to `rspec`. The `--format` (`-f`) option is especially useful for seeing the details of the tests: `-fd` (`--format documentation`) prints the description of each example as it runs.

Example:

```shell
$ rake test -- -l action/version -o "-fd"
...
bundle exec rspec -fd spec/action/version_spec.rb

The "version" action
  with --version
    prints the version information
  with -V
    prints the version information
  with -V -l
    prints the version information

Finished in 0.76765 seconds (files took 0.33716 seconds to load)
3 examples, 0 failures
```
