      *>--- conformance-case
      *> id: 1985-GR-III_2-p274
      *> rules: [1985-GR-III.2-p274, 1985-SR-III.2-p275,
      *>    1985-GR-III.2-p80]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:III.2 p274 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-05.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECT85.
      * 1985 III.2 Section / Section Header / Segment-Number: sections
      * of zero, one and two paragraphs; both Environment Division
      * section headers; one- and two-digit segment-numbers.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "G05SECT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR         PIC X.
       WORKING-STORAGE SECTION.
       01  C          PIC 9 VALUE 0.
       01  C-E PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           PERFORM S-ZERO.
           PERFORM S-ONE.
           PERFORM S-TWO.
           PERFORM S-SEG.
           MOVE C TO C-E
           DISPLAY "C=" C-E.
           STOP RUN.
       S-ZERO SECTION.
       S-ONE SECTION 5.
       O1.
           ADD 1 TO C.
       S-TWO SECTION 7.
       T1.
           ADD 1 TO C.
       T2.
           ADD 1 TO C.
       S-SEG SECTION 50.
       G1.
           ADD 1 TO C.
