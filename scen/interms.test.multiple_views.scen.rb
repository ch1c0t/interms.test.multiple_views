# frozen_string_literal: true

require "scen/rspec"

RSpec.describe "Interms multiple executable views acceptance" do
  scenario "runs and switches between independent TUI executables" do
    step "start the multi-view launcher in a pseudo-terminal" do
      @terminal = tui(name: "interms-multiple-views", columns: 110, rows: 34)
      @terminal.start([ENV.fetch("MULTIPLE_VIEWS_BIN", "./bin/interms.test.multiple_views")])
      @terminal.expect_visible("INTERMS MULTI-VIEW INTEGRATION SAMPLE", "OVERVIEW VIEW", "Refresh count: 0")
    end

    step "verify all three child executables are running sessions" do
      @terminal.press("C-Space", "l")
      @terminal.expect_visible("AVAILABLE SESSIONS", "overview", "activity", "details", "RUNNING")
      @terminal.press("Escape")
      @terminal.expect_visible("OVERVIEW VIEW")
    end

    step "send input to the overview executable" do
      @terminal.type("r")
      @terminal.expect_visible("Refresh count: 1")
    end

    step "switch to activity and send it an event key" do
      @terminal.press("C-Space", "n")
      @terminal.expect_visible("ACTIVITY VIEW", "Events recorded: 0")
      @terminal.type("a")
      @terminal.expect_visible("Events recorded: 1", "Event 1: input received by activity")
    end

    step "switch to details and change its private state" do
      @terminal.press("C-Space", "n")
      @terminal.expect_visible("DETAILS VIEW", "Detail value: 0")
      @terminal.type("+")
      @terminal.expect_visible("Detail value: 1")
    end

    step "return to activity and verify its state survived switching" do
      @terminal.press("C-Space", "p")
      @terminal.expect_visible("ACTIVITY VIEW", "Events recorded: 1", "Event 1: input received by activity")
    end

    step "return to overview and verify its state survived switching" do
      @terminal.press("C-Space", "p")
      @terminal.expect_visible("OVERVIEW VIEW", "Refresh count: 1")
    end

    step "quit the parent manager and its child processes" do
      @terminal.press("C-Space", "q")
      @terminal.wait_for_exit(timeout: 5)
    end
  end
end
