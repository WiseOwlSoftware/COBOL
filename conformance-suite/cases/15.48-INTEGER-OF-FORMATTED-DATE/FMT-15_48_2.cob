      *>--- conformance-case
      *> id: FMT-15_48_2
      *> rules: [FMT-15.48.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.48.2 (INTEGER-OF-FORMATTED-DATE function). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the WEAK drafts (checked against the 2023 text, §2023:15.48.4
      *> RV1) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOFDATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC X(10) VALUE "2024-03-15".
       01 WS-N PIC 9(7).
       01 WS-M PIC 9(7).
       PROCEDURE DIVISION.
           COMPUTE WS-N = FUNCTION INTEGER-OF-FORMATTED-DATE
               ("YYYY-MM-DD" WS-D)
           COMPUTE WS-M = FUNCTION INTEGER-OF-DATE (20240315)
           IF WS-N = WS-M
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
