      *>--- conformance-case
      *> id: 2014-FMT-8_8_4_1_7_1
      *> rules: [2014-FMT-8.8.4.1.7.1, 2002-FMT-8.8.4.1.7.1,
      *>    FMT-8.8.4.8.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.8.4.1.7.1 (Omitted-argument condition). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMNOIS.
       PROCEDURE DIVISION.
           CALL "OMSUB" AS NESTED USING OMITTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMSUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X.
       PROCEDURE DIVISION USING OPTIONAL A.
           IF A OMITTED DISPLAY "Y1" ELSE DISPLAY "N1" END-IF
           IF A NOT OMITTED DISPLAY "Y2" ELSE DISPLAY "N2" END-IF
           GOBACK.
       END PROGRAM OMSUB.
       END PROGRAM OMNOIS.
