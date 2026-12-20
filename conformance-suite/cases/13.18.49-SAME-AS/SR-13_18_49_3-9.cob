      *>--- conformance-case
      *> id: SR-13_18_49_3-9
      *> rules: [SR-13.18.49.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.49.3 SR9 (SAME AS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PROTO.
          05 P-A PIC X(3).
          05 P-B PIC 9(2).
       01 HOLDER.
          05 H-COPY SAME AS PROTO.
          05 H-NUM SAME AS P-B OF PROTO.
       PROCEDURE DIVISION.
           MOVE "ABC" TO P-A OF H-COPY
           MOVE 42 TO P-B OF H-COPY
           MOVE 7 TO H-NUM
           DISPLAY H-COPY
           DISPLAY H-NUM
           STOP RUN.
