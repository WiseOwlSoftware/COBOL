      *>--- conformance-case
      *> id: suite14-procedure-header-raising-first
      *> rules: [FMT-14.2.1, 2014-FMT-14.2.1, 2002-FMT-14.1.1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_procedure_header_phrase_order
      *> source-format: fixed
      *>---
      *> The general format of the procedure division header writes the
      *> RETURNING phrase before the RAISING phrase; here RAISING stands
      *> first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WH4HP2Z.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "A".
       01 V PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "WH4HP2ZN" AS NESTED USING W RETURNING V
           DISPLAY W V
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WH4HP2ZN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X.
       01 M PIC X.
       PROCEDURE DIVISION USING L RAISING
<<         EC-USER-SUITE RETURNING M.
       MAIN-P.
           MOVE "R" TO M
           GOBACK.
       END PROGRAM WH4HP2ZN.
       END PROGRAM WH4HP2Z.
