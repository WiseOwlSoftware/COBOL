      *>--- conformance-case
      *> id: set_float_nan_quiet_and_signaling
      *> rules: [GR-14.9.39.4-34, GR-14.9.39.4-35,
      *>    2014-GR-14.9.35.3-34, 2014-GR-14.9.35.3-35,
      *>    SR-14.9.39.3-32, 2014-SR-14.9.35.2-32]
      *> accept: {from: 2014}
      *> requires: [A.3-17]
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.3 GR34: with FLOAT-NOT-A-NUMBER the content "is
      *> set to a canonical representation of a quiet NaN"; GR35: with
      *> FLOAT-NOT-A-NUMBER-SIGNALING, of "a signaling NaN". The
      *> payload is the implementor's, so no byte is read: the class
      *> condition tells the two apart (§2014:8.8.4.1.3.3 GR3i, GR3j,
      *> GR3k) and says that neither is a finite number (GR3n).
      *>
      *> One line per SET: Q for quiet, S for signaling, N for a NaN of
      *> either kind, F for a finite number; a dot where the condition
      *> is false. The items start at 1, which is finite. SIGN NEGATIVE
      *> changes the sign alone.
      *> §2014:14.9.35.2 SR32: identifier-14 "shall reference a data
      *> item described with a standard floating-point usage", here
      *> FLOAT-BINARY-32 and FLOAT-BINARY-64.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X32 USAGE FLOAT-BINARY-32.
       01  X64 USAGE FLOAT-BINARY-64.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO X32 X64.
           PERFORM SHOW-32.
           PERFORM SHOW-64.
           SET CONTENT OF X32 X64 TO FLOAT-NOT-A-NUMBER.
           PERFORM SHOW-32.
           PERFORM SHOW-64.
           SET CONTENT OF X32 X64 TO FLOAT-NOT-A-NUMBER-SIGNALING.
           PERFORM SHOW-32.
           PERFORM SHOW-64.
           SET CONTENT OF X32 X64 TO FLOAT-NOT-A-NUMBER
               SIGN NEGATIVE.
           PERFORM SHOW-32.
           PERFORM SHOW-64.
           STOP RUN.
       SHOW-32.
           MOVE "...." TO R.
           IF X32 IS FLOAT-NOT-A-NUMBER-QUIET
               MOVE "Q" TO R (1:1).
           IF X32 IS FLOAT-NOT-A-NUMBER-SIGNALING
               MOVE "S" TO R (2:1).
           IF X32 IS FLOAT-NOT-A-NUMBER MOVE "N" TO R (3:1).
           IF X32 IS NUMERIC MOVE "F" TO R (4:1).
           DISPLAY "32 " R.
       SHOW-64.
           MOVE "...." TO R.
           IF X64 IS FLOAT-NOT-A-NUMBER-QUIET
               MOVE "Q" TO R (1:1).
           IF X64 IS FLOAT-NOT-A-NUMBER-SIGNALING
               MOVE "S" TO R (2:1).
           IF X64 IS FLOAT-NOT-A-NUMBER MOVE "N" TO R (3:1).
           IF X64 IS NUMERIC MOVE "F" TO R (4:1).
           DISPLAY "64 " R.
