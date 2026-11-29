#!/bin/sh
D=/tmp/demo
mkdir -p $D/seen $D/block $D/tok
echo "Content-Type: application/json"
echo "Cache-Control: no-store"
echo ""
q(){ echo "$QUERY_STRING" | tr '&' '\n' | sed -n "s/^$1=//p" | head -n1 | tr -cd 'a-zA-Z0-9_-'; }
qraw(){ echo "$QUERY_STRING" | tr '&' '\n' | sed -n "s/^$1=//p" | head -n1; }
urldec(){ printf '%b' "$(echo "$1" | sed 's/%/\\x/g')"; }
A=$(q a); U=$(q u); T=$(q t); X=$(q x); M=$(q d)
P=$(urldec "$(qraw p)")
now=$(date +%s)
case "$M" in ''|*[!0-9]*) M=0;; esac
isadmin(){ [ -f "$D/tok/$T" ] && [ "$(cat $D/tok/$T)" = "admin" ]; }
isblocked(){ bf="$D/block/$1"; [ -f "$bf" ] || return 1; be=$(cat "$bf"); case "$be" in ''|*[!0-9]*) be=0;; esac
  if [ "$be" -gt 0 ] && [ "$be" -le "$now" ]; then rm -f "$bf"; return 1; fi; return 0; }
leftof(){ le=$(cat "$D/block/$1"); case "$le" in ''|*[!0-9]*) le=0;; esac; if [ "$le" -gt 0 ]; then echo $((le-now)); else echo 0; fi; }
setblock(){ if [ "$M" -gt 0 ]; then echo $((now + M*60)) > "$D/block/$1"; else echo 0 > "$D/block/$1"; fi; }
teams(){ cut -d: -f1 /root/demo-users | grep -v '^admin$'; }
case "$A" in
login)
  if [ -n "$U" ] && grep -Fqx "$U:$P" /root/demo-users 2>/dev/null; then
    tok=$(head -c 16 /dev/urandom | md5sum | cut -c1-20)
    echo "$U" > "$D/tok/$tok"
    [ "$U" != "admin" ] && echo "$now" > "$D/seen/$U"
    ad=false; [ "$U" = "admin" ] && ad=true
    echo "{\"ok\":true,\"t\":\"$tok\",\"u\":\"$U\",\"admin\":$ad}"
  else echo '{"ok":false}'; fi;;
beat)
  if [ -n "$T" ] && [ -f "$D/tok/$T" ]; then
    U=$(cat "$D/tok/$T")
    [ "$U" != "admin" ] && echo "$now" > "$D/seen/$U"
    B=false; L=0
    if isblocked "$U"; then B=true; L=$(leftof "$U"); fi
    echo "{\"ok\":true,\"u\":\"$U\",\"blocked\":$B,\"left\":$L}"
  else echo '{"ok":false}'; fi;;
list)
  if isadmin; then
    out=""
    for team in $(teams); do
      s=0; [ -f "$D/seen/$team" ] && s=$(cat "$D/seen/$team")
      on=false; [ $((now - s)) -le 5 ] && on=true
      b=false; L=0
      if isblocked "$team"; then b=true; L=$(leftof "$team"); fi
      out="$out{\"u\":\"$team\",\"on\":$on,\"b\":$b,\"left\":$L},"
    done
    echo "{\"ok\":true,\"users\":[${out%,}]}"
  else echo '{"ok":false}'; fi;;
block)
  if isadmin && [ -n "$X" ]; then setblock "$X"; echo '{"ok":true}'; else echo '{"ok":false}'; fi;;
unblock)
  if isadmin && [ -n "$X" ]; then rm -f "$D/block/$X"; echo '{"ok":true}'; else echo '{"ok":false}'; fi;;
blockall)
  if isadmin; then for team in $(teams); do setblock "$team"; done; echo '{"ok":true}'; else echo '{"ok":false}'; fi;;
unblockall)
  if isadmin; then rm -f $D/block/*; echo '{"ok":true}'; else echo '{"ok":false}'; fi;;
*) echo '{"ok":false}';;
esac
