: on-click ( -- )  \ Click hook: say the current time
sleeping? invert if
  nil get-hour :: ":" :: get-minute :: str-join
  say
then ;

: on-dbl-click ( -- )  \ Double click hook: play a random note
play-midi-ack
-1 play-midi ;

: on-ears ( -- )  \ Ears hook
play-midi-acquired
nil "left=" :: left-ear-position :: "&right=" :: right-ear-position :: str-join  \ payload
nil server-url @ :: "/hooks/ears.php" :: str-join  \ url
http-post
drop drop ;

: on-time ( -- )  \ Hour hook
sleeping? invert if  \ if not sleeping
nil server-url @ :: "/config/clock/" :: language @ :: "/" :: get-hour :: "/" :: 6 random 1 + :: ".mp3" :: str-join  \ url
play-url
then ;

: on-halftime ( -- )  \ Half-hour hook
sleeping? invert if  \ if not sleeping
nil server-url @ :: "/config/clockall/" :: language @ :: "/" :: 12 random 1 + :: ".mp3" :: str-join  \ url
play-url
then ;

: on-rfid ( rfid -- )  \ RFID hook
>r
nil "tag=" :: >r :: str-join  \ payload
nil server-url @ :: "/hooks/rfid.php" :: str-join  \ url
http-post
drop drop ;

: voicerss-lang ( -- lang )  \ Map firmware language code to VoiceRSS hl format
language @
dup "uk" = if drop "en-gb" exit then
dup "it" = if drop "it-it" exit then
dup "fr" = if drop "fr-fr" exit then
dup "es" = if drop "es-es" exit then
dup "de" = if drop "de-de" exit then
dup "pt" = if drop "pt-pt" exit then
;

: say ( text --  )  \ Text to speech
sleeping? if
  drop
else
  voicerss-key @ nil <> if
    url-encode >r
    nil "http://api.voicerss.org/?key=" :: voicerss-key @ :: "&hl=" :: voicerss-lang :: "&src=" :: r> :: "&c=MP3" :: str-join
    play-url
  else
    drop
  then
then ;
