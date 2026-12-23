      *>--- conformance-case
      *> id: 2014-FMT-8_3_1_2_5_1
      *> rules: [2014-FMT-8.3.1.2.5.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.3.1.2.5.1 (Figurative constant values). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIGS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3).
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ZERO TO X.
           IF X = ZERO AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "ZERO".
           MOVE ZEROES TO X.
           IF X = ZEROES AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "ZEROES".
           MOVE ZEROS TO X.
           IF X = ZEROS AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "ZEROS".
           MOVE SPACE TO X.
           IF X = SPACE AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "SPACE".
           MOVE SPACES TO X.
           IF X = SPACES AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "SPACES".
           MOVE QUOTE TO X.
           IF X = QUOTE AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "QUOTE".
           MOVE QUOTES TO X.
           IF X = QUOTES AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "QUOTES".
           MOVE HIGH-VALUE TO X.
           IF X = HIGH-VALUE AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "HIGH-VALUE".
           MOVE HIGH-VALUES TO X.
           IF X = HIGH-VALUES AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "HIGH-VALUES".
           MOVE LOW-VALUE TO X.
           IF X = LOW-VALUE AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "LOW-VALUE".
           MOVE LOW-VALUES TO X.
           IF X = LOW-VALUES AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "LOW-VALUES".
           MOVE ALL ZERO TO X.
           IF X = ZERO AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "ALL ZERO".
           MOVE ALL ZEROES TO X.
           IF X = ZEROES AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "ALL ZEROES".
           MOVE ALL ZEROS TO X.
           IF X = ZEROS AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "ALL ZEROS".
           MOVE ALL SPACE TO X.
           IF X = SPACE AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "ALL SPACE".
           MOVE ALL SPACES TO X.
           IF X = SPACES AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "ALL SPACES".
           MOVE ALL QUOTE TO X.
           IF X = QUOTE AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "ALL QUOTE".
           MOVE ALL QUOTES TO X.
           IF X = QUOTES AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "ALL QUOTES".
           MOVE ALL HIGH-VALUE TO X.
           IF X = HIGH-VALUE AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "ALL HIGH-VALUE".
           MOVE ALL HIGH-VALUES TO X.
           IF X = HIGH-VALUES AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "ALL HIGH-VALUES".
           MOVE ALL LOW-VALUE TO X.
           IF X = LOW-VALUE AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "ALL LOW-VALUE".
           MOVE ALL LOW-VALUES TO X.
           IF X = LOW-VALUES AND X(1:1) = X(3:1)
               ADD 1 TO N
           ELSE DISPLAY "ALL LOW-VALUES".
           DISPLAY N.
           MOVE ALL QUOTE TO X.
           DISPLAY X.
           MOVE ALL ZEROS TO X.
           DISPLAY X.
           STOP RUN.
