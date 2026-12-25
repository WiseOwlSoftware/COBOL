      *>--- conformance-case
      *> id: 2002-GR-14_5_12_2-2
      *> rules: [2002-GR-14.5.12.2-2, 2014-GR-14.6.12.2-4,
      *>    2014-GR-14.6.12.1.1-1, 2002-GR-14.5.12.1.1-1]
      *> accept: [2002, 2014]
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.2 GR2 (Condition handling). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEEDIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED PIC ZZ9.
       01 ED-X REDEFINES ED PIC X(3).
       01 NUM PIC 999.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DI-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       DI-PARA.
           DISPLAY "CAUGHT"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           MOVE "ABC" TO ED-X
           MOVE ED TO NUM
           DISPLAY "END"
           STOP RUN.
