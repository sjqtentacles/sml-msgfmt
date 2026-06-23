structure Tests = struct open Harness structure M = MsgFmt
fun run () = let
  val () = section "plural rules"
  val () = checkString "one" ("1 item", M.plural 1 "1 item" "5 items" "2 items")
  val () = checkString "few" ("2 items", M.plural 2 "1 item" "5 items" "2 items")
  val () = checkString "other" ("5 items", M.plural 5 "1 item" "5 items" "2 items")
in Harness.run () end end
