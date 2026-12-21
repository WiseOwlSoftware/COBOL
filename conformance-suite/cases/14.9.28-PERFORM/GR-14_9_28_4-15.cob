      *>--- conformance-case
      *> id: GR-14_9_28_4-15
      *> rules: [GR-14.9.28.4-15]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.28.4 GR15 (PERFORM statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.28.4 GR15) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCPERF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM
               ADD 1 TO N
               DISPLAY "A " N
               ADD 1 TO N
               DISPLAY "B " N
           WHEN EC-SIZE
               DISPLAY "EXC"
           END-PERFORM
           DISPLAY "END " N
           STOP RUN.
