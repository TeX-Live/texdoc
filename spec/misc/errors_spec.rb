require 'spec_helper'

RSpec.describe "Errors", :type => :aruba do
  include_context "messages"
  context "when no document can be found for the input" do
    let(:nonexist_pkg) { "some_unknown_name" }

    context "in view mode" do
      before(:each) { run_texdoc nonexist_pkg }

      it 'reports that there are no good matches' do
        expect(stderr).to include("Unfortunately, there are no good matches for")
      end
    end

    context "in mixed mode" do
      before(:each) { run_texdoc '-m', nonexist_pkg }

      it 'reports that there are no good matches' do
        expect(stderr).to include("Unfortunately, there are no good matches for")
      end
    end
  end
end
