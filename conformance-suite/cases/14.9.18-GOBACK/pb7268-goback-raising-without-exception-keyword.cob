      *>--- conformance-case
      *> id: pb7268-goback-raising-without-exception-keyword
      *> rules: [FMT-14.9.18.2]
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.18.2 (§2002:14.8.17.1): the raising-phrase is
      *>   RAISING { EXCEPTION exception-name-1 | identifier-1 |
      *>   LAST [EXCEPTION] }. EC-USER-SUBERR is an exception-name
      *>   written without the keyword EXCEPTION, so it stands as
      *>   identifier-1, which names no data item here. The refusal
      *>   names the missing keyword (kb/Work PB7268), at the word
      *>   (line 18, column 27), not "'EC-USER-SUBERR' is not defined".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB68G.
       PROCEDURE DIVISION RAISING EC-USER-SUBERR.
       MAIN-P.
           DISPLAY "BEFORE"
           GOBACK RAISING EC-USER-SUBERR.
