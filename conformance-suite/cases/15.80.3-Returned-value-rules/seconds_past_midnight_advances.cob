      *>--- conformance-case
      *> id: seconds_past_midnight_advances
      *> rules: [RV-15.80.3-2, RV-15.4.1-p3, GR-14.9.9.4-1,
      *>    GR-14.9.9.1-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> §2023:15.80.3 RV2: the value is the current local time of day,
      *> so a reference one second later returns another value, although
      *> §2023:15.4.1 speaks of one value for all instances
      *> (determination D-SECONDS-PAST-MIDNIGHT).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPMADV.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BEFORE-PAUSE PIC 9(5)V9(7).
       01 AFTER-PAUSE PIC 9(5)V9(7).
       PROCEDURE DIVISION.
           MOVE FUNCTION SECONDS-PAST-MIDNIGHT TO BEFORE-PAUSE
           CONTINUE AFTER 1 SECONDS
           MOVE FUNCTION SECONDS-PAST-MIDNIGHT TO AFTER-PAUSE
           IF AFTER-PAUSE = BEFORE-PAUSE
              DISPLAY "SAME"
           ELSE
              DISPLAY "DIFFERENT"
           END-IF
      *> A run that passes midnight finds a small second value.
           IF AFTER-PAUSE < BEFORE-PAUSE
              ADD 86400 TO AFTER-PAUSE
                 ON SIZE ERROR DISPLAY "TOO LARGE"
              END-ADD
           END-IF
           IF AFTER-PAUSE >= BEFORE-PAUSE + 0.9
              DISPLAY "ADVANCED"
           END-IF
           STOP RUN.
