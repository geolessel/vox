defmodule Vox.Builder.FileWriterTest do
  use ExUnit.Case, async: false

  alias Vox.Builder
  alias Vox.Builder.FileWriter

  @safety_message "For safety reasons, your output dir can't start with `/` or `..`"

  setup do
    previous_output_dir = Application.get_env(:vox, :output_dir)

    on_exit(fn ->
      Application.put_env(:vox, :output_dir, previous_output_dir)
    end)

    :ok
  end

  describe "write/1 output_dir safety" do
    test "raises the safety message for an absolute output_dir" do
      Application.put_env(:vox, :output_dir, "/tmp/vox-html")

      assert_raise RuntimeError, @safety_message, fn ->
        FileWriter.write(%Builder{})
      end
    end

    test "raises the safety message for an output_dir that starts with .." do
      Application.put_env(:vox, :output_dir, "../outside")

      assert_raise RuntimeError, @safety_message, fn ->
        FileWriter.write(%Builder{})
      end
    end

    test "does not raise MatchError for unsafe output_dir values" do
      Application.put_env(:vox, :output_dir, "/absolute/path")

      error =
        assert_raise RuntimeError, fn ->
          FileWriter.write(%Builder{})
        end

      refute match?(%MatchError{}, error)
      assert error.message == @safety_message
    end

    test "accepts a relative output_dir" do
      output_dir = "_html_file_writer_test"
      Application.put_env(:vox, :output_dir, output_dir)
      File.rm_rf!(output_dir)

      on_exit(fn ->
        File.rm_rf!(output_dir)
      end)

      assert :ok = FileWriter.write(%Builder{})
      assert File.dir?(output_dir)
    end
  end
end
