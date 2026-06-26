structure MsgFmt :> MSGFMT =
struct
  datatype category = Zero | One | Two | Few | Many | Other

  datatype rule = English | French | Slavic | Other'

  exception NoOther

  fun select English n = if n = 1 then One else Other
    | select French n = if n = 0 orelse n = 1 then One else Other
    | select Slavic n =
        let val a = Int.abs n
            val m10 = a mod 10
            val m100 = a mod 100
        in
          if a = 1 then One
          else if (m10 >= 2 andalso m10 <= 4)
                  andalso not (m100 >= 12 andalso m100 <= 14)
          then Few
          else Many
        end
    | select Other' _ = Other

  fun categoryName Zero = "zero"
    | categoryName One = "one"
    | categoryName Two = "two"
    | categoryName Few = "few"
    | categoryName Many = "many"
    | categoryName Other = "other"

  fun selectByName r n = categoryName (select r n)

  fun lookup (c, []) = NONE
    | lookup (c, (k, v) :: rest) = if c = k then SOME v else lookup (c, rest)

  fun cardinal r n forms =
    let val other = case lookup (Other, forms) of
                        SOME v => v
                      | NONE => raise NoOther
    in case lookup (select r n, forms) of
           SOME v => v
         | NONE => other
    end

  fun plural n one other few =
    if n = 1 then one else if n >= 2 andalso n <= 4 then few else other
end
