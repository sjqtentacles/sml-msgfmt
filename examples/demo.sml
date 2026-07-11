(* demo.sml - CLDR cardinal plural category selection for English, French,
   and Slavic rules, plus the `cardinal` and legacy `plural` helpers.
   Deterministic: pure functions over literal counts. *)

structure M = MsgFmt

val counts = [0, 1, 2, 3, 5, 11]

val () = print "selectByName over counts [0,1,2,3,5,11]:\n"
val () =
  List.app
    (fn (name, rule) =>
        print ("  " ^ name ^ ": "
               ^ String.concatWith " "
                   (List.map (fn n => Int.toString n ^ "=" ^ M.selectByName rule n) counts)
               ^ "\n"))
    [("English", M.English), ("French", M.French), ("Slavic", M.Slavic)]

val forms = [(M.One, "one item"), (M.Few, "a few items"), (M.Other, "many items")]

val () = print "\ncardinal with pre-rendered forms (Slavic rule):\n"
val () =
  List.app
    (fn n => print ("  " ^ Int.toString n ^ " -> " ^ M.cardinal M.Slavic n forms ^ "\n"))
    [1, 2, 5]

val () = print "\nlegacy plural helper plural(n, one, other, few):\n"
val () =
  List.app
    (fn n => print ("  plural " ^ Int.toString n ^ " -> " ^ M.plural n "one" "other" "few" ^ "\n"))
    [1, 2, 5]
