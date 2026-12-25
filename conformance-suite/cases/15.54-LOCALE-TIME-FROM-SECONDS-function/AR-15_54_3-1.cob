      *>--- conformance-case
      *> id: AR-15_54_3-1
      *> rules: [AR-15.54.3-1, RV-15.6-T21.48, 2014-RV-15.6-T22.44,
      *>    2014-RV-15.50-p2, 2014-AR-15.50.2-1]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.54.3 AR1 (LOCALE-TIME-FROM-SECONDS function). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The values are the two ends of the standard numeric time form
      *> and one between: "a standard numeric time form value shall be
      *> greater than or equal to zero and less than 86,400"
      *> (§2023:7.3.17.4 GR5). Zero is midnight. A compiler that takes
      *> 0 for an incorrect argument does not give that time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LTFSEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SECS PIC 9(5) VALUE 3661.
       PROCEDURE DIVISION.
           IF FUNCTION LOCALE-TIME-FROM-SECONDS(WS-SECS)
              = FUNCTION LOCALE-TIME("010101")
               DISPLAY "SAME 3661"
           ELSE
               DISPLAY "DIFF 3661"
           END-IF
           IF FUNCTION LOCALE-TIME-FROM-SECONDS(86399)
              = FUNCTION LOCALE-TIME("235959")
               DISPLAY "SAME 86399"
           ELSE
               DISPLAY "DIFF 86399"
           END-IF
           IF FUNCTION LOCALE-TIME-FROM-SECONDS(0)
              = FUNCTION LOCALE-TIME("000000")
               DISPLAY "SAME 0"
           ELSE
               DISPLAY "DIFF 0"
           END-IF
           STOP RUN.
