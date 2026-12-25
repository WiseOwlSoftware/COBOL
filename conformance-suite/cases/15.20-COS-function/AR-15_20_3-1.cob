      *>--- conformance-case
      *> id: AR-15_20_3-1
      *> rules: [AR-15.20.3-1, RV-15.6-T21.14, RV-15.20.1-p1,
      *>    RV-15.20.1-p2, 2014-RV-15.17-p1, 2014-FMT-15.17.1,
      *>    RV-15.20.4-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.20.3 AR1 (COS function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COSTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ARG-ZERO  PIC 9 VALUE 0.
       01 ARG-PI    PIC 9V9(8) VALUE 3.14159265.
       01 RES       PIC S9V9(4).
       PROCEDURE DIVISION.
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
           STOP RUN.
