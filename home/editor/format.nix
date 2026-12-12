{ ... }:
{
  home.file.".editorconfig".text = ''
    root = true

    [*]
    charset = utf-8
    end_of_line = lf
    insert_final_newline = true
    trim_trailing_whitespace = true
    indent_style = space
    indent_size = 2

    [*.{c,h,cpp,cc,cxx,hpp,hh,hxx,py,rs,zig,java,kt,kts,cs,php,nim}]
    indent_size = 4

    [*.{go,mod}]
    indent_style = tab
    indent_size = 4

    [{Makefile,makefile,*.mk}]
    indent_style = tab

    [*.md]
    trim_trailing_whitespace = false
  '';

  home.file.".clang-format".text = ''
    BasedOnStyle: Google
    IndentWidth: 4
    AccessModifierOffset: -4
    DerivePointerAlignment: false
    PointerAlignment: Left
    ColumnLimit: 80
  '';

  home.file.".clang-tidy".text = ''
    Checks: >
      bugprone-*,
      clang-analyzer-*,
      modernize-*,
      performance-*,
      portability-*,
      readability-*,
      -modernize-use-trailing-return-type,
      -readability-magic-numbers,
      -readability-identifier-length
    FormatStyle: file
  '';

  # without compile_commands.json clangd defaults to clang, which finds no libc headers on nixos
  # pointing it at gcc lets --query-driver ask the real compiler for include paths
  xdg.configFile."clangd/config.yaml".text = ''
    CompileFlags:
      Compiler: gcc
    Completion:
      AllScopes: true
    Diagnostics:
      UnusedIncludes: Strict
      MissingIncludes: Strict
    InlayHints:
      Enabled: true
      ParameterNames: true
      DeducedTypes: true
    Hover:
      ShowAKA: true
    Index:
      Background: Build
    ---
    If:
      PathMatch: .*\.(cpp|cc|cxx|hpp|hh|hxx)
    CompileFlags:
      Compiler: g++
  '';

  home.file.".prettierrc.json".text = builtins.toJSON {
    printWidth = 80;
    tabWidth = 2;
    semi = true;
    singleQuote = false;
    trailingComma = "all";
    bracketSpacing = true;
    arrowParens = "always";
    endOfLine = "lf";
  };

  xdg.configFile."rustfmt/rustfmt.toml".text = ''
    edition = "2021"
    max_width = 100
    tab_spaces = 4
    newline_style = "Unix"
    use_field_init_shorthand = true
  '';

  xdg.configFile."ruff/ruff.toml".text = ''
    line-length = 80

    [format]
    quote-style = "double"

    [lint]
    select = ["E", "F", "W", "I", "B", "UP", "SIM"]
  '';

  xdg.configFile."stylua.toml".text = ''
    column_width = 100
    line_endings = "Unix"
    indent_type = "Spaces"
    indent_width = 2
    quote_style = "AutoPreferDouble"
    call_parentheses = "Always"
    collapse_simple_statement = "FunctionOnly"
  '';

  home.file.".shellcheckrc".text = ''
    external-sources=true
  '';

  home.file.".sqlfluff".text = ''
    [sqlfluff]
    dialect = postgres
  '';
}
