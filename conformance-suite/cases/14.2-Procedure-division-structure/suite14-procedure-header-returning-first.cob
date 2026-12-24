      *>--- conformance-case
      *> id: suite14-procedure-header-returning-first
      *> rules: [FMT-14.2.1, 2014-FMT-14.2.1, 2002-FMT-14.1.1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_procedure_header_phrase_order
      *> source-format: fixed
      *>---
      *> The general format of the procedure division header writes the
      *> using-phrase before the RETURNING phrase; here RETURNING stands
      *> first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W9J7ZOW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "A".
       01 V PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "W9J7ZOWN" AS NESTED USING W RETURNING V
           DISPLAY W V
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W9J7ZOWN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X.
       01 M PIC X.
<<     PROCEDURE DIVISION RETURNING M USING L
           RAISING EC-USER-SUITE.
       MAIN-P.
           MOVE "R" TO M
           GOBACK.
       END PROGRAM W9J7ZOWN.
       END PROGRAM W9J7ZOW.
