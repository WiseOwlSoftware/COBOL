      *>--- conformance-case
      *> id: AR-15_20_3-1
      *> rules: [AR-15.20.3-1, RV-15.6-T21.14, RV-15.20.1-p1,
      *>    RV-15.20.1-p2, 2014-RV-15.17-p1, 2014-FMT-15.17.1,
      *>    RV-15.20.4-1, 2014-RV-15.6-T22.11, 1989-RV-A.2.10.4-1,
      *>    2002-RV-15.15.3-1, 2014-RV-15.17.3-1]
      *> accept: {from: 85}
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §2023:15.20.3 AR1 (COS function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> §2023:15.20.4 RV1: the value "is greater than or equal to -1
      *> and less than or equal to +1", for every argument: OUTSIDE
      *> counts the arguments from -10.00 to 10.00, 0.01 apart, whose
      *> cosine is above 1 or below -1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COSTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ARG-ZERO  PIC 9 VALUE 0.
       01 ARG-PI    PIC 9V9(8) VALUE 3.14159265.
       01 RES       PIC S9V9(4).
       01 WIDE      PIC S9(3)V9(9).
       01 IDX       PIC S9(5).
       01 ARG       PIC S9(3)V99.
       01 OUTSIDE   PIC 9(4) VALUE 0.
       01 OUTSIDE-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION COS(ARG-ZERO) > 0.99
              AND FUNCTION COS(ARG-ZERO) < 1.01
               DISPLAY "COS0 OK"
           ELSE
               DISPLAY "COS0 BAD"
           END-IF
           IF FUNCTION COS(ARG-PI) < -0.99
              AND FUNCTION COS(ARG-PI) > -1.01
               DISPLAY "COSPI OK"
           ELSE
               DISPLAY "COSPI BAD"
           END-IF
           COMPUTE RES = FUNCTION COS(1.5707963 * 2 / 3)
           IF RES > 0.49 AND RES < 0.51
               DISPLAY "COSPI3 OK"
           ELSE
               DISPLAY "COSPI3 BAD"
           END-IF
           PERFORM VARYING IDX FROM -1000 BY 1 UNTIL IDX > 1000
               COMPUTE ARG = IDX / 100
               COMPUTE WIDE = FUNCTION COS(ARG)
               IF WIDE > 1 OR WIDE < -1
                   ADD 1 TO OUTSIDE
               END-IF
           END-PERFORM
           MOVE OUTSIDE TO OUTSIDE-E
           DISPLAY "OUTSIDE" OUTSIDE-E
           STOP RUN.
