      *>--- conformance-case
      *> id: FMT-15_47_2
      *> rules: [FMT-15.47.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.47.2 (INTEGER-OF-DAY function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IODTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N1 PIC 9(7).
       01 WS-N2 PIC 9(7).
       01 WS-N3 PIC 9(7).
       01 WS-N4 PIC 9(7).
       01 WS-JUL PIC 9(7) VALUE 1605001.
       PROCEDURE DIVISION.
           COMPUTE WS-N1 = FUNCTION INTEGER-OF-DAY (1601001)
           COMPUTE WS-N2 = FUNCTION INTEGER-OF-DAY (1601365)
           COMPUTE WS-N3 = FUNCTION INTEGER-OF-DAY (1602001)
           COMPUTE WS-N4 = FUNCTION INTEGER-OF-DAY (WS-JUL)
           DISPLAY WS-N1
           DISPLAY WS-N2
           DISPLAY WS-N3
           DISPLAY WS-N4
           IF FUNCTION INTEGER-OF-DAY (2000060) =
              FUNCTION INTEGER-OF-DATE (20000229)
              DISPLAY "EQUAL"
           ELSE
              DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
