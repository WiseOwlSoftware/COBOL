      *>--- conformance-case
      *> id: GR-6_5-4
      *> rules: [GR-6.5-4, GR-6.5-p1, 2014-GR-6.3.4-p5, 2014-GR-6.5-p1,
      *>    2014-GR-6.5-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:6.5 GR4 (Reference format). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTCONT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TEXT PIC X(12) VALUE "KEEP  "-
           "THIS".
       PROCEDURE DIVISION.
           DISPLAY "ABC"-
               "DEF"
           DISPLAY "[" WS-TEXT "]"
           DISPLAY "X  "-
                "  Y|"
           STOP RUN.
