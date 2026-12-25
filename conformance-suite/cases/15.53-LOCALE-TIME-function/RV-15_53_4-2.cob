      *>--- conformance-case
      *> id: RV-15_53_4-2
      *> rules: [RV-15.53.4-2, DOC-A.4.9-4, RV-15.6-T21.47]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.53.4 RV2 (LOCALE-TIME function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.53.4 RV2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The format is the locale's. The locale named shows the hour,
      *> the minute and the second (the harness promises it).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LTIME.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 PIC X(6) VALUE "093015".
       01 T2 PIC X(6) VALUE "093016".
       01 T3 PIC X(6) VALUE "093115".
       01 T4 PIC X(6) VALUE "103015".
       01 R1 PIC X(60).
       01 R1B PIC X(60).
       01 R2 PIC X(60).
       01 R3 PIC X(60).
       01 R4 PIC X(60).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-TIME(T1 L1) TO R1
           MOVE FUNCTION LOCALE-TIME(T1 L1) TO R1B
           MOVE FUNCTION LOCALE-TIME(T2 L1) TO R2
           MOVE FUNCTION LOCALE-TIME(T3 L1) TO R3
           MOVE FUNCTION LOCALE-TIME(T4 L1) TO R4
           IF R1 = R1B
              DISPLAY "SAME TIME SAME TEXT"
           ELSE
              DISPLAY "SAME TIME DIFFERENT TEXT"
           END-IF
           IF R1 NOT = R2
              DISPLAY "SECONDS SHOWN"
           ELSE
              DISPLAY "SECONDS MISSING"
           END-IF
           IF R1 NOT = R3
              DISPLAY "MINUTES SHOWN"
           ELSE
              DISPLAY "MINUTES MISSING"
           END-IF
           IF R1 NOT = R4
              DISPLAY "HOURS SHOWN"
           ELSE
              DISPLAY "HOURS MISSING"
           END-IF
           STOP RUN.
