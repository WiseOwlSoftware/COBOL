      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-23-2
      *> rules: [2014-SR-13.18.40.2-23, 2002-SR-13.16.38.2-22]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: 2014-SR-13_18_40_2-23-2-control
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.2 SR23 (§2002:13.16.38.2 SR22): the symbols CR
      *> and DB, when used, shall be the rightmost symbol in
      *> character-string-1. A 9 follows DB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICDBMID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC 99DB9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
