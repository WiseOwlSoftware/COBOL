      *>--- conformance-case
      *> id: GR-7_3_21_4-3
      *> rules: [GR-7.3.21.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.21.4 GR3 (PROPAGATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:7.3.21.4 GR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ALL CHECKING ON
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
       DECLARATIVES.
       OVF-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW.
       OVF-PARA.
           DISPLAY "CAUGHT IN MAIN"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           CALL "SUBP"
           DISPLAY "MAIN END"
           STOP RUN.
       END PROGRAM MAINP.
       >>PROPAGATE OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(3).
       PROCEDURE DIVISION.
           STRING "ABCDE" DELIMITED BY SIZE INTO S
           DISPLAY "SUB " S
           GOBACK.
       END PROGRAM SUBP.
