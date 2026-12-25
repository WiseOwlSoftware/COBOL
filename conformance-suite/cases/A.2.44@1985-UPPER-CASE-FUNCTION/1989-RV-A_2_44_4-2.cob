      *>--- conformance-case
      *> id: 1989-RV-A_2_44_4-2
      *> rules: [1989-RV-A.2.44.4-2, 1989-RV-A.2.44.1-p1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.44.4 RV2 (THE UPPER-CASE FUNCTION). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995). WS-PAD ends
      *> in three spaces, which belong to the length of the result.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UCLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-IN   PIC X(3) VALUE "abc".
       01  WS-PAD  PIC X(5) VALUE "ab".
       01  WS-LEN  PIC 9(2).
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-LEN =
               FUNCTION LENGTH (FUNCTION UPPER-CASE (WS-IN)).
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E.
           DISPLAY "[" FUNCTION UPPER-CASE (WS-IN) "]".
           DISPLAY "[" FUNCTION UPPER-CASE (WS-PAD) "]".
           STOP RUN.
