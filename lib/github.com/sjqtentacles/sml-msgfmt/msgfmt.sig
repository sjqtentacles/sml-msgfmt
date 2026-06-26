signature MSGFMT =
sig
  (* CLDR cardinal plural categories. Not every language uses all six. *)
  datatype category = Zero | One | Two | Few | Many | Other

  (* A locale's cardinal plural rule: maps a count to its category. *)
  datatype rule =
      English    (* one: n = 1; other: everything else                         *)
    | French     (* one: n = 0 or 1; other: otherwise                          *)
    | Slavic     (* Polish-style one/few/many (e.g. pl, ru approx.)            *)
    | Other'     (* the trivial rule: every count is `Other`                   *)

  (* `select r n` is the CLDR category that count `n` falls into under rule `r`. *)
  val select : rule -> int -> category

  (* `categoryName c` is the lowercase CLDR keyword ("one", "few", ...). *)
  val categoryName : category -> string

  (* `selectByName r n` is `categoryName (select r n)`. *)
  val selectByName : rule -> int -> string

  (* `cardinal r n forms` picks the pre-rendered string for `n` under rule `r`.
     `forms` associates categories with strings; the `Other` entry is required
     and used as the fallback when the selected category is absent. Raises
     `NoOther` if `forms` has no `Other` entry. *)
  exception NoOther
  val cardinal : rule -> int -> (category * string) list -> string

  (* Legacy convenience: `plural n one other few` keeps the original Slavic-ish
     small-number behaviour (one for 1, few for 2-4, other otherwise).
     Argument order is (n, one, other, few). *)
  val plural : int -> string -> string -> string -> string
end
