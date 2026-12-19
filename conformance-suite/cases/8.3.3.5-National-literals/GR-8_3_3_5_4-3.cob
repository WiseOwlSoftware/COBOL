      *>--- conformance-case
      *> id: GR-8_3_3_5_4-3
      *> rules: [GR-8.3.3.5.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.5.4 GR3 (National literals). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:8.3.3.5.4 GR3a) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: Comparing with the alphanumeric WS-X
      *> converts it to national by an implementor-defined
      *> correspondence (8.8.4.1, 14.9.25 GR6), so EQUAL rested on an
      *> implementor choice; comparing with the concatenation N"A" &
      *> N"B" & N"C" makes EQUAL follow from GR3 alone. Output
      *> unchanged. (§2023:8.3.3.5.4 GR3a)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N   PIC N(3) USAGE NATIONAL.
       01 WS-X   PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           MOVE N"ABC" TO WS-N
           IF WS-N = N"A" & N"B" & N"C"
              DISPLAY "EQUAL"
           ELSE
              DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
