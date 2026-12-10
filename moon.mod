name = "vicTop-cw/vsql-mbt"

version = "0.1.1"

readme = "README.md"

repository = "https://github.com/vicTop-cw/vsql-mbt"

license = "Apache-2.0"

keywords = [ "sql", "compiler", "dialect", "moonbit", "data-engineering" ]

preferred_target = "wasm"

description = "vsql-mbt: an annotated-SQL workflow compiler frontend in MoonBit. --@var / --@check / --@sql / --@save annotations in, target-dialect SQL out. No executor, no database connections, dual js/native backends."

import {
  "moonbitlang/async@0.22.11",
  "moonbitlang/x@0.5.9",
}
