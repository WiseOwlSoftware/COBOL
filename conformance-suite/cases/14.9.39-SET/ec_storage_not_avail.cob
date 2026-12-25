*>--- conformance-case
*> id: ec_storage_not_avail
*> rules: [GR-14.9.39.4-37, GR-14.9.39.4-38, GR-14.6.13.1.6-T13.152]
*> accept: {from: 2023}
*> requires: [A.3-46, A.4.5]
*> source-format: free
*>---
      *> SET [SIZE OF] dynamic-length-item TO arithmetic-expression-5 (ISO §2023:14.9.39 Format 16, COBOL-2023): the
      *> nonfatal EC-STORAGE-NOT-AVAIL condition. GR37 — a value that does not evaluate to a nonnegative number sets
      *> the length to 0 and sets EC-STORAGE-NOT-AVAIL; the sign test is on the EVALUATED value, so a fractional
      *> negative in (-1,0) still triggers it (before the toward-zero truncation). GR38 — a value that is greater than the item's
      *> maximum size, not one equal to it (5), clamps to that maximum and sets EC-STORAGE-NOT-AVAIL. A within-range SET raises nothing (the
      *> negative control). All amounts here are data items (arithmetic-expression-5); the integer-2 literal form is
      *> compile-time bounded by SR34. Observed via FUNCTION EXCEPTION-STATUS (a 31-char left-justified name; 31
      *> spaces when no exception exists).
      >>TURN EC-STORAGE-NOT-AVAIL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EC-STORAGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D    PIC X DYNAMIC LENGTH LIMIT IS 5.
       01 WS-THREE PIC 9    VALUE 3.
       01 WS-FIVE PIC 9    VALUE 5.
       01 WS-FRAC PIC S9V9  VALUE -0.5.
       01 WS-NEG  PIC S9    VALUE -1.
       01 WS-BIG  PIC 99    VALUE 9.
       01 WS-N    PIC 9(2).
01  WS-N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDE" TO WS-D.
      *> valid resize (5 -> 3): within range, raises nothing (the negative control).
           SET SIZE OF WS-D TO WS-THREE.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           MOVE WS-N TO WS-N-E
           DISPLAY "OK LEN=" WS-N-E " EC[" FUNCTION EXCEPTION-STATUS "]".
      *> GR38, the maximum size itself (5): not greater, raises nothing.
           SET SIZE OF WS-D TO WS-FIVE.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           MOVE WS-N TO WS-N-E
           DISPLAY "MAX LEN=" WS-N-E " EC[" FUNCTION EXCEPTION-STATUS "]".
      *> GR37, zero: a nonnegative number, so the length is 0 and nothing is raised (fails if a positive number is asked for).
           SET SIZE OF WS-D TO WS-THREE - 3.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           MOVE WS-N TO WS-N-E
           DISPLAY "ZERO LEN=" WS-N-E " EC[" FUNCTION EXCEPTION-STATUS "]".
      *> GR37 fractional negative (-0.5): the evaluated value is negative -> length 0 + EC-STORAGE-NOT-AVAIL.
           SET SIZE OF WS-D TO WS-FRAC.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           MOVE WS-N TO WS-N-E
           DISPLAY "FRAC LEN=" WS-N-E " EC[" FUNCTION EXCEPTION-STATUS "]".
      *> GR37 integer negative (-1) -> length 0 + EC-STORAGE-NOT-AVAIL.
           SET SIZE OF WS-D TO WS-NEG.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           MOVE WS-N TO WS-N-E
           DISPLAY "NEG LEN=" WS-N-E " EC[" FUNCTION EXCEPTION-STATUS "]".
      *> GR38 above the LIMIT (9 > 5) -> clamp to 5 + EC-STORAGE-NOT-AVAIL.
           MOVE "XY" TO WS-D.
           SET SIZE OF WS-D TO WS-BIG.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           MOVE WS-N TO WS-N-E
           DISPLAY "CLAMP LEN=" WS-N-E " EC[" FUNCTION EXCEPTION-STATUS "]".
           STOP RUN.
