# sml-msgfmt

[![CI](https://github.com/sjqtentacles/sml-msgfmt/actions/workflows/ci.yml/badge.svg)](https://github.com/sjqtentacles/sml-msgfmt/actions/workflows/ci.yml)

A message **plural-form selector** for Standard ML with locale-aware
[CLDR](https://cldr.unicode.org/index/cldr-spec/plural-rules) cardinal plural
categories. Maps a count to its plural category (`one`, `few`, `many`,
`other`, ...) under a named locale rule, and picks the matching pre-rendered
string.

## API

```sml
datatype category = Zero | One | Two | Few | Many | Other
datatype rule = English | French | Slavic | Other'

val select       : rule -> int -> category    (* count -> CLDR category    *)
val categoryName : category -> string          (* "one", "few", "many", ... *)
val selectByName : rule -> int -> string        (* categoryName o select     *)

exception NoOther
val cardinal : rule -> int -> (category * string) list -> string

(* legacy: argument order is (n, one, other, few) *)
val plural : int -> string -> string -> string -> string
```

### Rules

| rule       | categories                                                                    |
|------------|-------------------------------------------------------------------------------|
| `English`  | `one` (n = 1), `other`                                                         |
| `French`   | `one` (n = 0 or 1), `other`                                                    |
| `Slavic`   | `one` (n = 1), `few` (n mod 10 in 2-4 and n mod 100 not in 12-14), `many`      |
| `Other'`   | always `other`                                                                 |

```sml
MsgFmt.select MsgFmt.English 1    (* One   *)
MsgFmt.select MsgFmt.English 2    (* Other *)
MsgFmt.select MsgFmt.French 0     (* One   *)
MsgFmt.select MsgFmt.Slavic 3     (* Few   *)
MsgFmt.select MsgFmt.Slavic 5     (* Many  *)
MsgFmt.select MsgFmt.Slavic 22    (* Few   *)
```

### `cardinal`: pick a pre-rendered form

`cardinal r n forms` selects the string whose category matches `select r n`,
falling back to the `Other` entry (which is required; its absence raises
`NoOther`).

```sml
val forms = [(MsgFmt.One,  "1 plik"),
             (MsgFmt.Few,  "%d pliki"),
             (MsgFmt.Many, "%d plikow"),
             (MsgFmt.Other,"%d plikow")]

MsgFmt.cardinal MsgFmt.Slavic 1 forms   (* "1 plik"    *)
MsgFmt.cardinal MsgFmt.Slavic 3 forms   (* "%d pliki"  *)
MsgFmt.cardinal MsgFmt.Slavic 7 forms   (* "%d plikow" *)
```

### Legacy `plural`

```sml
(* note the argument order: n, one, other, few *)
MsgFmt.plural 1 "1 file" "N files" "a few files"   (* "1 file"      *)
MsgFmt.plural 3 "1 file" "N files" "a few files"   (* "a few files" *)
MsgFmt.plural 9 "1 file" "N files" "a few files"   (* "N files"     *)
```

## Scope and limitations

- Only cardinal plural rules for a handful of representative locales
  (`English`, `French`, `Slavic`/Polish-style) are built in; ordinal rules and
  the full CLDR locale set are out of scope.
- `select` operates on integer counts only — no decimal/fraction visible-digit
  operands (`v`, `f`, `t`), and no number interpolation, `{count}` placeholder
  substitution, gender, or message catalog. You supply already-formatted
  strings.

## Installing with smlpkg

```sh
smlpkg add github.com/sjqtentacles/sml-msgfmt
smlpkg sync
```

Reference from your `.mlb`:

```
lib/github.com/sjqtentacles/sml-msgfmt/msgfmt.mlb
```

## Building and testing

```sh
make test        # MLton
make test-poly   # Poly/ML
make all-tests   # both
make clean
```

## Project layout

```
sml.pkg
Makefile
lib/github.com/sjqtentacles/sml-msgfmt/
  msgfmt.sig
  msgfmt.sml     CLDR cardinal categories + locale rules + selection
  msgfmt.mlb
test/
  test.sml       category selection, cardinal, legacy plural
```

## License

MIT. See [LICENSE](LICENSE).
