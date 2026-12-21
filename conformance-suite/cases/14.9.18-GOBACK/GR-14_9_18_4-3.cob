      *>--- conformance-case
      *> id: GR-14_9_18_4-3
      *> rules: [GR-14.9.18.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.18.4 GR3 (GOBACK statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOBK1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START"
           PERFORM DO-END
           DISPLAY "NOT REACHED"
           STOP RUN.
       DO-END.
           DISPLAY "IN PARAGRAPH"
           GOBACK.
       END PROGRAM GOBK1.
