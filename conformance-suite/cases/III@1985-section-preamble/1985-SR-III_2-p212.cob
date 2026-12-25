      *>--- conformance-case
      *> id: 1985-SR-III_2-p212
      *> rules: [1985-SR-III.2-p212, 1985-GR-III.2-p80,
      *>    1985-FMT-IV.6.1.3.1, 1985-FMT-VI.3.2.1.1, 1985-FMT-VI.3.4.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:III.2 p212 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-04.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P212PARA.
       AUTHOR.
       INSTALLATION.
       DATE-WRITTEN.
       DATE-COMPILED.
       SECURITY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER.
       OBJECT-COMPUTER.
       SPECIAL-NAMES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P-START.
           GO TO P-EMPTY.
       P-EMPTY.
       P-ONE.
           ADD 1 TO N.
       P-TWO.
           ADD 1 TO N. ADD 1 TO N.
       P-END.
           IF N = 3
               DISPLAY "P212 OK"
           ELSE
               MOVE N TO N-E
               DISPLAY "P212 FAIL " N-E.
           STOP RUN.
