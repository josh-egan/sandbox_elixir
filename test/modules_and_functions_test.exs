# https://elixir.hexdocs.pm/modules-and-functions.html
#
# Module names are global. To avoid clashes with other test files, define the
# modules you test inside the test module, e.g. ModulesAndFunctionsTest.Math.

defmodule Math do
  def sum(a, b), do: a + b
  def sum(a, b, c), do: a + b + c
  def sum(a, b, c, d), do: a + b + c + d
  def sum(list) when is_list(list), do: Enum.sum(list)

  def multiply(a, b), do: recursive_multiply([a, b])
  def multiply(a, b, c), do: recursive_multiply([a, b, c])
  def multiply(a, b, c, d), do: recursive_multiply([a, b, c, d])
  def multiply(list) when is_list(list), do: recursive_multiply(list)

  defp recursive_multiply([]), do: 1
  defp recursive_multiply([head | tail]) when is_number(head), do: head * recursive_multiply(tail)

  def zero?(0), do: true
  def zero?(i) when is_integer(i), do: false
end

defmodule Converter do
  def to_number(n), do: do_to_number(n)

  def to_numbers(list) when is_list(list) do
    Enum.map(list, &do_to_number/1)
  end

  defp do_to_number(n) when is_number(n), do: n
  defp do_to_number(true), do: 1
  defp do_to_number(false), do: 0

  defp do_to_number(s) when is_binary(s) do
    s = String.trim(s)

    case {Integer.parse(s), Float.parse(s)} do
      {{int, ""}, _} -> int
      {_, {float, ""}} -> float
      _ -> raise ArgumentError, "not a numeric string: #{inspect(s)}"
    end
  end

  defp do_to_number(other),
    do: raise(ArgumentError, "cannot convert #{inspect(other)} to a number")
end

defmodule ModulesTest do
  use ExUnit.Case

  # Functions are grouped into modules: String.length("hello") is 5;
  # defmodule creates a module and def defines a function in it:
  # defmodule Math do def sum(a, b) do a + b end end, then Math.sum(1, 2) is 3;
  # module names start with an uppercase letter, function names with a lowercase letter or _

  test "can call system modules and functions" do
    assert String.length("asdf") == 4
  end

  test "can call custom modules and functions" do
    assert Math.sum(3, 5) == 8
    assert Math.sum(3, 9, 2) == 14
    assert Math.sum(8, 2, 9, 4) == 23
    assert Math.sum([1, 2, 3, 4, 5, 6, 7, 8, 9, 10]) == 55
  end
end

defmodule ScriptingTest do
  use ExUnit.Case

  # .ex files are compiled, .exs files are scripts; Elixir treats both the same, the difference is intent;
  # `elixir math.exs` runs a script, `iex math.exs` loads it into iex so you can call Math directly
end

defmodule FunctionDefinitionTest do
  use ExUnit.Case

  # def makes a public function; defp makes a private one that only the module itself can call,
  # so Math.do_sum(1, 2) from outside raises UndefinedFunctionError;
  # multiple clauses are tried in order, and guards narrow them:
  # def zero?(0) and def zero?(x) when is_integer(x);
  # Math.zero?(0) is true, Math.zero?(1) is false, Math.zero?([1, 2, 3]) and Math.zero?(0.0) raise FunctionClauseError;
  # a trailing ? means the function returns a boolean;
  # def zero?(0), do: true is the one-line form (the do: keyword list from the last chapter)

  test "can call a public function that uses a private function under the hood" do
    assert Math.multiply(3, 4) == 12
    assert Math.multiply(7, 2, 4) == 56
    assert Math.multiply(9, 7, 2, 3) == 378
    assert Math.multiply([9, 7, 2, 3]) == 378
    assert_raise FunctionClauseError, fn -> Math.multiply("1", "2") end
    assert_raise FunctionClauseError, fn -> Math.multiply([1, 2, 3, 4, 5, 6, 7, "8"]) end
  end

  test "can call public functions in chains" do
    result = [1, true, "42", " 3.5 ", 2.0] |> Converter.to_numbers() |> Math.multiply()
    assert result == 294

    result = [1, true, "42", " 3.5 ", 2.0] |> Converter.to_numbers() |> Math.sum()
    assert result == 49.5
  end

  test "can use a `?` character in a function name. this is considered best practice for a function that returns a boolean" do
    assert Math.zero?(3) == false
    assert Math.zero?(0) == true
  end
end

defmodule TestDefaultArgs do
  def join(a, b, sep \\ "_"), do: "#{a}#{sep}#{b}"
end

defmodule DefaultArgumentsTest do
  use ExUnit.Case

  # def join(a, b, sep \\ " ") gives sep a default: join("Hello", "world") is "Hello world",
  # join("Hello", "world", "_") is "Hello_world";
  # the default expression is evaluated on each call that uses it, not when the function is defined;
  # with multiple clauses, declare defaults once in a function head with no body: def join(a, b, sep \\ " "),
  # then name unused args with _ in the clauses: def join(a, b, _sep) when b == "" do a end;
  # a function head can't have patterns or guards

  test "can define a function that applies a default value for missing args" do
    assert TestDefaultArgs.join("hi", "there") == "hi_there"
  end

  test "can provide a function with default values an overriding value" do
    assert TestDefaultArgs.join("you", "great", " are ") == "you are great"
  end
end

defmodule UnderstandingAliasesTest do
  use ExUnit.Case

  # An alias is a capitalized name that becomes an atom at compile time: String is :"Elixir.String";
  # is_atom(String) is true, to_string(String) is "Elixir.String", :"Elixir.String" == String is true;
  # the Elixir. prefix keeps Elixir modules apart from Erlang ones:
  # List.flatten is :"Elixir.List".flatten, and Erlang modules are plain atoms: :lists.flatten([1, [2], 3]) is [1, 2, 3]
end

defmodule ModuleNestingTest do
  use ExUnit.Case

  # defmodule Foo do defmodule Bar do end end defines Foo and Foo.Bar,
  # and inside Foo you can call Bar by its short name;
  # module names are isolated: Foo.Bar doesn't need Foo to exist, and the two modules are independent;
  # outside the nesting, use the full name Foo.Bar, or alias Foo.Bar (next chapter)
end
