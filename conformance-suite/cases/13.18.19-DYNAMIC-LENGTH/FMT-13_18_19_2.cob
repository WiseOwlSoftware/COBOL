      *>--- conformance-case
      *> id: FMT-13_18_19_2
      *> rules: [FMT-13.18.19.2, DOC-A.4.5-1, FMT-13.16.2]
      *> accept: {from: 2023}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:13.18.19.2 (DYNAMIC LENGTH clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DYN-STR PIC X DYNAMIC LENGTH LIMIT IS 10.
       PROCEDURE DIVISION.
           MOVE "ABC" TO DYN-STR
           DISPLAY "[" DYN-STR "]"
           MOVE "HELLO" TO DYN-STR
           DISPLAY "[" DYN-STR "]"
           MOVE "Z" TO DYN-STR
           DISPLAY "[" DYN-STR "]"
           STOP RUN.
