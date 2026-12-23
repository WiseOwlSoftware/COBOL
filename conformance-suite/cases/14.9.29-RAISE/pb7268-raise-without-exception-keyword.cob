      *>--- conformance-case
      *> id: pb7268-raise-without-exception-keyword
      *> rules: [FMT-14.9.29.2, 2014-FMT-14.9.28.1]
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.29.2 (§2002:14.8.28.1): RAISE { EXCEPTION
      *>   exception-name-1 | identifier-1 }. EC-SIZE-OVERFLOW is an
      *>   exception-name written without the keyword EXCEPTION, so it
      *>   stands as identifier-1, which names no data item here. The
      *>   refusal names the missing keyword (kb/Work PB7268), not
      *>   "'EC-SIZE-OVERFLOW' is not defined".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB68R.
       PROCEDURE DIVISION.
       MAIN-P.
           RAISE EC-SIZE-OVERFLOW
           STOP RUN.
