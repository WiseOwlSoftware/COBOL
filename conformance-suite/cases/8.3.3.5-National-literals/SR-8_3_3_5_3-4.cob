      *>--- conformance-case
      *> id: SR-8_3_3_5_3-4
      *> rules: [SR-8.3.3.5.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.5.3 SR4 (National literals). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:8.3.3.5.4 GR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: The number of hex digits per national
      *> character is implementor-specified (8.3.3.5.3 SR5); with 2
      *> digits per character the literal is 4 characters and truncates
      *> in N(2). N(4) makes SAME/DIFF hold for 2, 4 or 8 digits.
      *> (§2023:8.3.3.5.4 GR4)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NXHEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC N(4).
       PROCEDURE DIVISION.
           MOVE NX"00AF00FA" TO W
           IF W = NX"00AF00FA"
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFF"
           END-IF
           IF W = NX"00FA00AF"
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFF"
           END-IF
           STOP RUN.
