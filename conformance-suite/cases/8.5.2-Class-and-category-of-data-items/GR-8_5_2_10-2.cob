      *>--- conformance-case
      *> id: GR-8_5_2_10-2
      *> rules: [GR-8.5.2.10-2, 2014-GR-8.5.2.8-2, GR-8.5.2.10-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.10 GR2 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> 2023 hand audit of the WEAK drafts (checked against the 2023
      *> text, §2023:13.16.3 SR9c) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> Corrected by hand: Legal (VALUE N-literal without PICTURE
      *> implies PIC N(3), category national), but DISPLAY-OF's
      *> national-to-alphanumeric correspondence is implementor-defined
      *> (§2023:15.26.4 RV1); compare against N"ABC" instead.
      *> (§2023:13.16.3 SR9c)
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. NATCAT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-N VALUE N"ABC".
000600 PROCEDURE DIVISION.
000700     IF WS-N = N"ABC" DISPLAY "NATIONAL EQ" END-IF
000800     STOP RUN.
