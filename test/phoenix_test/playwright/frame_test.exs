defmodule PhoenixTest.Playwright.FrameTest do
  use ExUnit.Case, async: true

  alias PhoenixTest.Playwright.Frame

  describe "expect_result/2" do
    test "reads result.matches from drivers before Playwright 1.61" do
      assert {:ok, true} = Frame.expect_result(%{result: %{matches: true}}, false)
      assert {:ok, false} = Frame.expect_result(%{result: %{matches: false}}, true)
    end

    test "a reply with no result is a met expectation (Playwright 1.61+)" do
      assert {:ok, true} = Frame.expect_result(%{id: 7}, false)
      assert {:ok, false} = Frame.expect_result(%{id: 7, result: %{}}, true)
    end

    test "an error with error_details is a missed expectation (Playwright 1.61+)" do
      miss = %{id: 7, error: %{error: %{message: "Timeout"}}, error_details: %{timed_out: true}}

      assert {:ok, false} = Frame.expect_result(miss, false)
      assert {:ok, true} = Frame.expect_result(miss, true)
    end

    test "any other error is returned as an error" do
      error = %{id: 7, error: %{error: %{name: "TargetClosedError"}}}

      assert {:error, ^error} = Frame.expect_result(error, false)
    end
  end
end
