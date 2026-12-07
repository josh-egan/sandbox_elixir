# https://elixir.hexdocs.pm/alias-require-and-import.html
#
# Module names are global. To avoid clashes with other test files, give the
# modules you define here names that are unique to this file.
#
# alias Foo.Bar, as: Bar   -> call it Bar instead of Foo.Bar
# require Foo              -> needed before you can use Foo's macros
# import Foo               -> call Foo's functions without the Foo. prefix
# use Foo                  -> let Foo inject code into the current module
# alias, require, and import are "directives": they are lexically scoped.

defmodule AliasTest do
  use ExUnit.Case

  # alias Math.List, as: List makes List expand to Math.List for the rest of the module;
  # the original List is still reachable as Elixir.List;
  # without :as, the alias is the last segment: alias Math.List is the same as alias Math.List, as: List;
  # an alias inside a function (def plus ... alias Math.List ...) applies only in that function
end

defmodule RequireTest do
  use ExUnit.Case

  # public functions are always available, but macros are expanded at compile time and need require;
  # Integer.is_odd(3) without require raises UndefinedFunctionError ("there is a macro with the same name");
  # after require Integer, Integer.is_odd(3) is true;
  # is_odd is a macro so it can be used in guards;
  # require is lexically scoped too
end

defmodule ImportTest do
  use ExUnit.Case

  # import List, only: [duplicate: 2] lets you call duplicate(:ok, 3), which is [:ok, :ok, :ok];
  # only public functions can be imported;
  # :only is optional but recommended; :except imports everything except the listed functions;
  # import is lexically scoped: an import inside some_function/0 is visible only there;
  # prefer alias over import in your own code, because alias keeps the origin of a call clear
end

defmodule UseTest do
  use ExUnit.Case

  # use Feature, option: :value compiles to:
  #   require Feature
  #   Feature.__using__(option: :value)
  # so the used module can inject imports, functions, or module state into yours;
  # use ExUnit.Case, async: true is the example you already rely on in every test file;
  # because use can run any code, read the module's docs first, and don't use it where alias or import would do
end

defmodule MultiAliasTest do
  use ExUnit.Case

  # alias, import, require, and use all accept several modules at once:
  # alias MyApp.{Foo, Bar, Baz}
end
