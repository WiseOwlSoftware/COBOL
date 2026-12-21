      *>--- conformance-case
      *> id: GR-6_1-1
      *> rules: [GR-6.1-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:6.1 GR1 (Reference format). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. REFFMT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-MSG PIC X(19) VALUE "REFERENCE FORMAT OK".
000600 PROCEDURE DIVISION.
000700     DISPLAY WS-MSG
000800     DISPLAY "LAST STRING ENDS GROUP"
000900     STOP RUN.
