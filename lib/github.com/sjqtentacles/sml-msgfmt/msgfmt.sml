structure MsgFmt :> MSGFMT =
struct
  fun plural n one other few =
    if n = 1 then one else if n >= 2 andalso n <= 4 then few else other
end
