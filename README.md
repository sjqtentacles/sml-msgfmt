# sml-msgfmt

[![CI](https://github.com/sjqtentacles/sml-msgfmt/actions/workflows/ci.yml/badge.svg)](https://github.com/sjqtentacles/sml-msgfmt/actions/workflows/ci.yml)

A tiny message **plural-form selector** for Standard ML. Picks one of three
pre-rendered message strings based on a count, using a simple
`one` / `few` / `other` rule.

## API

```sml
MsgFmt.plural : int -> string -> string -> string -> string
(*               n      one       other     few                  *)
```

Selection rule:

| count `n`        | form returned |
|------------------|---------------|
| `n = 1`          | `one`         |
| `2 ≤ n ≤ 4`      | `few`         |
| otherwise (incl. 0, ≥5) | `other` |

```sml
(* note the argument order: n, one, other, few *)
MsgFmt.plural 1 "1 file" "N files" "a few files"   (* "1 file"      *)
MsgFmt.plural 3 "1 file" "N files" "a few files"   (* "a few files" *)
MsgFmt.plural 9 "1 file" "N files" "a few files"   (* "N files"     *)
```

## Scope and limitations

- A single fixed rule (`one` for 1, `few` for 2–4, `other` otherwise). This
  resembles some Slavic small-number forms but is **not** CLDR-compliant and is
  not locale-selectable.
- You pass already-formatted strings; there is no number interpolation,
  `{count}` placeholder substitution, gender, or message catalog.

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
  msgfmt.sml     one/few/other plural selection
  msgfmt.mlb
test/
  test.sml       boundary counts (0,1,2,4,5,...)
```

## License

MIT. See [LICENSE](LICENSE).
