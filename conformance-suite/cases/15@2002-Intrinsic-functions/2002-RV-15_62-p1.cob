      *>--- conformance-case
      *> id: 2002-RV-15_62-p1
      *> rules: [2002-RV-15.62-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.62 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RANDDST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-R      PIC 9V9(9).
       01 W-I      PIC 9(4).
       01 W-LOW    PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-R = FUNCTION RANDOM (13)
           PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 1000
               COMPUTE W-R = FUNCTION RANDOM
               IF W-R < 0.5
                   ADD 1 TO W-LOW
               END-IF
           END-PERFORM
           IF W-LOW > 400 AND W-LOW < 600
               DISPLAY "DISTRIBUTION RECTANGULAR"
           ELSE
               DISPLAY "DISTRIBUTION SKEWED"
           END-IF
           STOP RUN.
