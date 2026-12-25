      *>--- conformance-case
      *> id: 2014-AR-15_42_2-1
      *> rules: [2014-AR-15.42.2-1, 2014-FMT-15.42.1, 2002-AR-15.36.2-1,
      *>    AR-15.46.3-1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:15.42.2 AR1 (INTEGER-OF-DATE function). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AR1IOD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D PIC 9(9).
       01  E PIC Z(8)9.
       01  R PIC 9(7).
       01  V PIC X(7).
       PROCEDURE DIVISION.
       DECLARATIVES.
       BAD SECTION.
           USE AFTER EC EC-ARGUMENT-FUNCTION.
       BAD-P.
           MOVE "INVALID" TO V.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE 16001231 TO D PERFORM P.
           MOVE 16010101 TO D PERFORM P.
           MOVE 99991231 TO D PERFORM P.
           MOVE 100000101 TO D PERFORM P.
           MOVE 20230001 TO D PERFORM P.
           MOVE 20230101 TO D PERFORM P.
           MOVE 20231231 TO D PERFORM P.
           MOVE 20231301 TO D PERFORM P.
           MOVE 20230100 TO D PERFORM P.
           MOVE 20230131 TO D PERFORM P.
           MOVE 20230132 TO D PERFORM P.
           MOVE 20230430 TO D PERFORM P.
           MOVE 20230431 TO D PERFORM P.
           MOVE 20230229 TO D PERFORM P.
           MOVE 20240229 TO D PERFORM P.
           MOVE 19000229 TO D PERFORM P.
           STOP RUN.
       P.
           MOVE "VALID" TO V.
           COMPUTE R = FUNCTION INTEGER-OF-DATE (D).
           MOVE D TO E.
           DISPLAY E " " V.
