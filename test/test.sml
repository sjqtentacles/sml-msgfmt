structure Tests = struct open Harness structure M = MsgFmt

fun catName M.Zero = "zero" | catName M.One = "one" | catName M.Two = "two"
  | catName M.Few = "few" | catName M.Many = "many" | catName M.Other = "other"

fun checkCat name (e, a) = checkString name (catName e, catName a)

fun run () = let
  val () = section "legacy plural"
  val () = checkString "one" ("1 item", M.plural 1 "1 item" "5 items" "2 items")
  val () = checkString "few" ("2 items", M.plural 2 "1 item" "5 items" "2 items")
  val () = checkString "other" ("5 items", M.plural 5 "1 item" "5 items" "2 items")

  val () = section "English rule"
  val () = checkCat "en 1 -> one" (M.One, M.select M.English 1)
  val () = checkCat "en 0 -> other" (M.Other, M.select M.English 0)
  val () = checkCat "en 2 -> other" (M.Other, M.select M.English 2)
  val () = checkCat "en 100 -> other" (M.Other, M.select M.English 100)

  val () = section "French rule"
  val () = checkCat "fr 0 -> one" (M.One, M.select M.French 0)
  val () = checkCat "fr 1 -> one" (M.One, M.select M.French 1)
  val () = checkCat "fr 2 -> other" (M.Other, M.select M.French 2)

  val () = section "Slavic rule"
  val () = checkCat "sl 1 -> one" (M.One, M.select M.Slavic 1)
  val () = checkCat "sl 2 -> few" (M.Few, M.select M.Slavic 2)
  val () = checkCat "sl 4 -> few" (M.Few, M.select M.Slavic 4)
  val () = checkCat "sl 5 -> many" (M.Many, M.select M.Slavic 5)
  val () = checkCat "sl 11 -> many" (M.Many, M.select M.Slavic 11)
  val () = checkCat "sl 12 -> many" (M.Many, M.select M.Slavic 12)
  val () = checkCat "sl 22 -> few" (M.Few, M.select M.Slavic 22)
  val () = checkCat "sl 25 -> many" (M.Many, M.select M.Slavic 25)
  val () = checkCat "sl 0 -> many" (M.Many, M.select M.Slavic 0)

  (* the Polish rule: 21 is many (it would be one in Russian) *)
  val () = checkCat "sl 21 -> many" (M.Many, M.select M.Slavic 21)

  val () = section "negative counts use the absolute value"
  val () = checkCat "en ~1 -> one" (M.One, M.select M.English ~1)
  val () = checkCat "en ~2 -> other" (M.Other, M.select M.English ~2)
  val () = checkCat "fr ~1 -> one" (M.One, M.select M.French ~1)
  val () = checkCat "fr ~2 -> other" (M.Other, M.select M.French ~2)
  val () = checkCat "sl ~1 -> one" (M.One, M.select M.Slavic ~1)
  val () = checkCat "sl ~2 -> few" (M.Few, M.select M.Slavic ~2)
  val () = checkCat "sl ~12 -> many" (M.Many, M.select M.Slavic ~12)
  val () = checkCat "sl ~21 -> many" (M.Many, M.select M.Slavic ~21)
  val () = checkCat "sl ~22 -> few" (M.Few, M.select M.Slavic ~22)
  (* the most negative int, whose magnitude is not an int; its last digits
     depend on the compiler's int width *)
  val () = checkBool "sl minInt"
    (true,
     case Int.minInt of
         NONE => true
       | SOME n =>
           let val a = IntInf.abs (IntInf.fromInt n)
               val m10 = IntInf.toInt (IntInf.mod (a, IntInf.fromInt 10))
               val m100 = IntInf.toInt (IntInf.mod (a, IntInf.fromInt 100))
               val few = m10 >= 2 andalso m10 <= 4
                         andalso not (m100 >= 12 andalso m100 <= 14)
           in M.select M.Slavic n = (if few then M.Few else M.Many)
              handle Overflow => false
           end)

  val () = section "Other' rule"
  val () = checkCat "trivial 1 -> other" (M.Other, M.select M.Other' 1)
  val () = checkCat "trivial 99 -> other" (M.Other, M.select M.Other' 99)

  val () = section "categoryName / selectByName"
  val () = checkString "name one" ("one", M.categoryName M.One)
  val () = checkString "name many" ("many", M.categoryName M.Many)
  val () = checkString "selectByName en 1" ("one", M.selectByName M.English 1)
  val () = checkString "selectByName sl 5" ("many", M.selectByName M.Slavic 5)

  val () = section "cardinal selection"
  val forms = [(M.One, "1 plik"), (M.Few, "%d pliki"), (M.Many, "%d plikow"), (M.Other, "%d plikow")]
  val () = checkString "card sl 1" ("1 plik", M.cardinal M.Slavic 1 forms)
  val () = checkString "card sl 3" ("%d pliki", M.cardinal M.Slavic 3 forms)
  val () = checkString "card sl 7" ("%d plikow", M.cardinal M.Slavic 7 forms)
  val () = checkString "card falls back to other"
             ("def", M.cardinal M.Slavic 3 [(M.One, "1"), (M.Other, "def")])
  val () = checkRaises "cardinal without Other raises"
             (fn () => M.cardinal M.English 1 [(M.One, "1")])
in Harness.run () end end
