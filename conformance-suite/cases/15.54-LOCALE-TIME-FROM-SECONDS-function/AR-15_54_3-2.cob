      *>--- conformance-case
      *> id: AR-15_54_3-2
      *> rules: [AR-15.54.3-2]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.54.3 AR2 (LOCALE-TIME-FROM-SECONDS function). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCTSEC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE MY-LOCALE IS "POSIX".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TIME   PIC X(40) VALUE SPACES.
       01  WS-LEN    PIC 9(4)  VALUE 0.
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS (3600 MY-LOCALE)
             TO WS-TIME
           COMPUTE WS-LEN =
             FUNCTION LENGTH (FUNCTION LOCALE-TIME-FROM-SECONDS
               (3600 MY-LOCALE))
           IF WS-TIME NOT = SPACES
              DISPLAY "TIME RETURNED"
           ELSE
              DISPLAY "TIME BLANK"
           END-IF
           IF WS-LEN > 0
              DISPLAY "LENGTH POSITIVE"
           ELSE
              DISPLAY "LENGTH ZERO"
           END-IF
           STOP RUN.
