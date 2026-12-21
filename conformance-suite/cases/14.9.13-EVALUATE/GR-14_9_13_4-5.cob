      *>--- conformance-case
      *> id: GR-14_9_13_4-5
      *> rules: [GR-14.9.13.4-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.13.4 GR5 (EVALUATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           EVALUATE X
               WHEN 1
               WHEN 2
                   DISPLAY "SHARED"
               WHEN 2
                   DISPLAY "SECOND"
               WHEN OTHER
                   DISPLAY "OTHER1"
           END-EVALUATE
           MOVE 5 TO X
           EVALUATE X
               WHEN 1
                   DISPLAY "ONE"
               WHEN OTHER
                   DISPLAY "OTHER2"
           END-EVALUATE
           EVALUATE X
               WHEN 1
                   DISPLAY "NOMATCH"
           END-EVALUATE
           DISPLAY "DONE"
           STOP RUN.
