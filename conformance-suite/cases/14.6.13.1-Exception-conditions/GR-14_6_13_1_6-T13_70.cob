      *>--- conformance-case
      *> id: GR-14_6_13_1_6-T13_70
      *> rules: [GR-14.6.13.1.6-T13.70, GR-14.6.13.1.6-T13.76,
      *>    GR-14.9.38.4-3, GR-14.6.13.1.6-T13.74]
      *> accept: {from: 2023}
      *> requires: [A.3-4, A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.6 (Exception conditions). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2023 new-09 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-MCS CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MCS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT        USAGE MESSAGE-TAG.
       01 REQ-REC   PIC X(8) VALUE "HELLO".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-MCS.
       D1-P.
           DISPLAY "DECL " FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           SEND TO "NOSUCHSERVER" FROM REQ-REC RETURNING MT
           END-SEND.
           DISPLAY "AFTER SEND".
           PERFORM
               RAISE EXCEPTION EC-MCS-NORMAL-TERMINATION
           WHEN EC-MCS
               DISPLAY "WHEN " FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
