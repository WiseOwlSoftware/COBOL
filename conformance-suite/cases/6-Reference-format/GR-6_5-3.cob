      *>--- conformance-case
      *> id: GR-6_5-3
      *> rules: [GR-6.5-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:6.5 GR3 (Reference format). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INLCMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(3) VALUE "ABC". *> VALUE "XYZ"
       PROCEDURE DIVISION.
           DISPLAY "LINE1" *> DISPLAY "NOT SHOWN"
           DISPLAY WS-X.
           DISPLAY "P*>Q".
           STOP RUN. *> trailing comment
