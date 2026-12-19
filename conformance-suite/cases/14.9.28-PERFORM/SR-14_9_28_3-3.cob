      *>--- conformance-case
      *> id: SR-14_9_28_3-3
      *> rules: [SR-14.9.28.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.28.3 SR3 (PERFORM statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING I FROM 1 BY 2 UNTIL I > 7
               DISPLAY I
               ADD 1 TO N
           END-PERFORM
           DISPLAY "COUNT " N
           DISPLAY "FINAL " I
           STOP RUN.
