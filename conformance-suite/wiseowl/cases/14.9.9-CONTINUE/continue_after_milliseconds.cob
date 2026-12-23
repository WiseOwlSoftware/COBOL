      *>--- conformance-case
      *> id: continue_after_milliseconds
      *> rules: [GR-14.9.9.4-1, DOC-A.1-39]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.9.4 GR1: "Any value of m that is greater than 2 is
      *> processor-dependent"; WiseOwl COBOL's m is 3 (DOC-A.1-39,
      *> DOC-A.3-8), so four waits of 0.2559 second suspend the run
      *> unit for 1.020 seconds and none of them is cut to zero.
      *> 0.0004 is less than one unit of m: the implicit COMPUTE has
      *> no ROUNDED phrase, so the temporary item holds zero, and the
      *> literal draws the warning of §2023:4.2.6 (COBOL9540). The
      *> interval in INTERVAL-ITEM is a data item's, whose content no
      *> compiler sees, and 0.0010000 has only zeros after its third
      *> digit: neither is warned of. A negative interval is set to
      *> zero (GR1 a).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTMS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 INTERVAL-ITEM PIC S9V9(4) VALUE 0.2559.
       01 NEGATIVE-ITEM PIC S9V9(4) VALUE -0.0004.
       01 BEFORE-PAUSE PIC 9(6)V9(7).
       01 AFTER-PAUSE PIC 9(6)V9(7).
       PROCEDURE DIVISION.
           MOVE FUNCTION SECONDS-PAST-MIDNIGHT TO BEFORE-PAUSE
           PERFORM 4 TIMES
              CONTINUE AFTER INTERVAL-ITEM SECONDS
           END-PERFORM
           MOVE FUNCTION SECONDS-PAST-MIDNIGHT TO AFTER-PAUSE
      *> A run that passes midnight finds a small second value.
           IF AFTER-PAUSE < BEFORE-PAUSE
              ADD 86400 TO AFTER-PAUSE
           END-IF
           IF AFTER-PAUSE >= BEFORE-PAUSE + 0.9
              DISPLAY "FOUR QUARTERS"
           ELSE
              DISPLAY "CUT SHORT"
           END-IF
           CONTINUE AFTER 0.0004 SECONDS
           DISPLAY "ZERO"
           CONTINUE AFTER 0.0010000 SECONDS
           CONTINUE AFTER NEGATIVE-ITEM SECONDS
           DISPLAY "DONE"
           STOP RUN.
