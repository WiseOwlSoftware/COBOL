      *>--- conformance-case
      *> id: 2002-RV-15_43-p2
      *> rules: [2002-RV-15.43-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.43 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 15.43 p2: "The type of this function is numeric." The test
      *> DISPLAYs unedited numeric items X and Y, which the suite's
      *> portability rules forbid; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MEANTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.9.
       01 Y PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE X = FUNCTION MEAN(1 2)
           DISPLAY X
           COMPUTE Y = FUNCTION MEAN(2 4 6) + 1
           DISPLAY Y
           IF FUNCTION MEAN(1 2) = 1.5
              DISPLAY "NUMERIC COMPARE OK"
           ELSE
              DISPLAY "NUMERIC COMPARE BAD"
           END-IF
           STOP RUN.
