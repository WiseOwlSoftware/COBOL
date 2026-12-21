      *>--- conformance-case
      *> id: pb7268-exit-program-raising-without-exception-keyword
      *> rules: [FMT-14.9.14.2]
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.14.2 (§2002:14.8.13.1): EXIT PROGRAM's
      *>   RAISING phrase is { EXCEPTION exception-name-1 | identifier-1
      *>   | LAST [EXCEPTION] }. EC-USER-SUBERR is an exception-name
      *>   written without the keyword EXCEPTION, so it stands as
      *>   identifier-1, which names no data item here. The refusal
      *>   names the missing keyword (kb/Work PB7268), not
      *>   "'EC-USER-SUBERR' is not defined".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB68X.
       PROCEDURE DIVISION RAISING EC-USER-SUBERR.
       MAIN-P.
           EXIT PROGRAM RAISING EC-USER-SUBERR.
