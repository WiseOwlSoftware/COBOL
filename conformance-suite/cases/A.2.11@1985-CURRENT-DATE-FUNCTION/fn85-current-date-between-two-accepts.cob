      *>--- conformance-case
      *> id: fn85-current-date-between-two-accepts
      *> rules: [1989-GR-A.2.11.1-p1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.11.1: CURRENT-DATE returns a value "that represents
      *> the calendar date, time of day, and local time differential
      *> factor provided by the system on which the function is
      *> evaluated." The date and the time that ACCEPT gives before and
      *> after the reference bound characters 3 to 16 of the value.
      *> Each date is accepted again after its time until both agree,
      *> so midnight does not come between them. Fails if the function
      *> returns another date or time, for example that of the
      *> compilation or universal time in a place that has another
      *> local time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85AF02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FIRST.
           02  FIRST-DATE  PIC 9(6).
           02  FIRST-TIME  PIC 9(8).
       01  FIRST-VALUE REDEFINES WS-FIRST PIC 9(14).
       01  WS-LAST.
           02  LAST-DATE   PIC 9(6).
           02  LAST-TIME   PIC 9(8).
       01  LAST-VALUE REDEFINES WS-LAST PIC 9(14).
       01  WS-AGAIN        PIC 9(6).
       01  WS-NOW.
           02  FILLER      PIC X(2).
           02  NOW-VALUE   PIC 9(14).
           02  FILLER      PIC X(5).
       PROCEDURE DIVISION.
       P-1.
           MOVE ZERO TO FIRST-DATE
           MOVE 1 TO WS-AGAIN
           PERFORM UNTIL WS-AGAIN = FIRST-DATE
               ACCEPT FIRST-DATE FROM DATE
               ACCEPT FIRST-TIME FROM TIME
               ACCEPT WS-AGAIN FROM DATE
           END-PERFORM
           MOVE FUNCTION CURRENT-DATE TO WS-NOW
           MOVE ZERO TO LAST-DATE
           MOVE 1 TO WS-AGAIN
           PERFORM UNTIL WS-AGAIN = LAST-DATE
               ACCEPT LAST-DATE FROM DATE
               ACCEPT LAST-TIME FROM TIME
               ACCEPT WS-AGAIN FROM DATE
           END-PERFORM
           IF NOW-VALUE < FIRST-VALUE
               DISPLAY "BEFORE THE FIRST ACCEPT"
           ELSE
               IF NOW-VALUE > LAST-VALUE
                   DISPLAY "AFTER THE LAST ACCEPT"
               ELSE
                   DISPLAY "BETWEEN THE ACCEPTS"
               END-IF
           END-IF
           STOP RUN.
