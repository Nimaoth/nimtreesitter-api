# Package

version       = "0.1.21"
author        = "Nimaoth"
description   = "tree-sitter wrapper for Nim"
license       = "MIT"

skipDirs = @["tests"]

# Dependencies

import std/[os, strutils]

var
  name = "treesitter"
  cmd = when defined(Windows): "cmd /c " else: ""
  cc = when defined(MacOSX): "clang" else: "gcc"

const
  treeSitterUrl = "https://github.com/tree-sitter/tree-sitter"
  treeSitterRev = "bf655c0beaf4943573543fa77c58e8006ff34971" # v0.25.6
  utf8procUrl = "https://github.com/JuliaStrings/utf8proc"
  utf8procRev = "4bfe012cb879a58a70715526e9db6a49486df571"
  revisionFile = ".nimtreesitter-rev"

proc replaceInFile(path, search, replacement: string) =
  let content = readFile(path)
  if not content.contains(search):
    raise newException(ValueError, "'" & search & "' not found in " & path)
  writeFile(path, content.replace(search, replacement))

# Downloads the given files/directories (sparse checkout patterns) of a repository to `dir`.
proc download(dir, url, rev, sparse: string) =
  echo "Download ", url, " at ", rev
  rmDir dir
  mkDir dir
  withDir dir:
    exec "git init ."
    exec "git remote add origin " & url
    exec "git config core.sparseCheckout true"
    writeFile(".git" / "info" / "sparse-checkout", sparse)
    exec "git fetch --depth=1 origin " & rev
    exec "git checkout --force FETCH_HEAD"

proc isUpToDate(dir, rev: string): bool =
  fileExists(dir / revisionFile) and readFile(dir / revisionFile).strip() == rev

# The bindings (`treesitter/api.nim`) are part of this repository, only the C sources are downloaded
# to `treesitter/lib` and `treesitter/utf8proc`.
task setupSources, "Download and patch the tree-sitter and utf8proc sources":
  let root = "treesitter"
  let tmp = root / ".download"

  # Left over from when the sources were checked out directly into this directory
  if dirExists(root / ".git"):
    rmDir root / ".git"

  if not isUpToDate(root / "lib", treeSitterRev):
    download(tmp, treeSitterUrl, treeSitterRev, "lib/*\n")
    rmDir root / "lib"
    cpDir tmp / "lib", root / "lib"
    rmDir tmp

    let src = root / "lib" / "src"
    when defined(windows):
      replaceInFile(src / "stack.c", "forceinline StackAction", "StackAction")
    replaceInFile(src / "wasm_store.c", "stdlib-symbols.txt", "wasm/stdlib-symbols.txt")
    replaceInFile(src / "wasm_store.c", "static inline", "static")
    cpFile src / "wasm" / "stdlib-symbols.txt", src / "stdlib-symbols.txt"
    writeFile(root / "lib" / revisionFile, treeSitterRev)

  if not isUpToDate(root / "utf8proc", utf8procRev):
    download(tmp, utf8procUrl, utf8procRev, "/*.c\n/*.h\n")
    rmDir root / "utf8proc"
    mkDir root / "utf8proc"
    for file in ["utf8proc.c", "utf8proc.h", "utf8proc_data.c"]:
      cpFile tmp / file, root / "utf8proc" / file
    rmDir tmp
    replaceInFile(root / "utf8proc" / "utf8proc_data.c", "static const utf8proc_uint16_t utf8proc_sequences",
      "#include \"utf8proc.h\"\nstatic const utf8proc_uint16_t utf8proc_sequences")
    writeFile(root / "utf8proc" / revisionFile, utf8procRev)

before install:
  setupSourcesTask()

# Not used by the normal setup. Regenerates treesitter/api.nim (and checks out the sources) from treesitter.cfg using nimgen.
# This checks out the sources as a git repository in treesitter/, which setupSources removes again.
task nimgen, "Generate api using nimgen":
  if gorgeEx(cmd & "nimgen").exitCode != 0:
    withDir(".."):
      exec "nimble install nimgen -y"
  exec cmd & "nimgen " & name & ".cfg"
  cpFile "treesitter/lib/src/wasm/stdlib-symbols.txt", "treesitter/lib/src/stdlib-symbols.txt"

task test, "Run tests":
  exec "nim c --" & cc & ".linkerexe:\"g++\" -r tests/t" & name & ".nim"
