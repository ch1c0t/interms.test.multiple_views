require "./spec_helper"

describe MultipleViews::View do
  it "defines the overview as an independent view" do
    view = MultipleViews::View.new(:overview)
    view.title.should eq("OVERVIEW VIEW")
    view.key_hint.should contain("r")
  end

  it "defines the activity view separately" do
    view = MultipleViews::View.new(:activity)
    view.title.should eq("ACTIVITY VIEW")
    view.key_hint.should contain("a")
  end

  it "defines the details view separately" do
    view = MultipleViews::View.new(:details)
    view.title.should eq("DETAILS VIEW")
    view.key_hint.should contain("+/-")
  end

  it "rejects unknown view names" do
    expect_raises(ArgumentError) { MultipleViews::View.new(:missing) }
  end
end
