      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5924-clause-sequence-legal-85
      *> rules: [1985-SR-IV.2.1-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.2.1 (cite.py: OK): "Clauses must be written in the sequence"
      *> DIVIDE's GIVING then REMAINDER in the printed sequence: 20/7 is
      *> quotient 2 remainder 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQ1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q PIC 9.
       01 R PIC 9.
       01  Q-E PIC X.
       01  R-E PIC X.
       PROCEDURE DIVISION.
       P1.
           DIVIDE 7 INTO 20 GIVING Q REMAINDER R.
           MOVE Q TO Q-E
           DISPLAY Q-E.
           MOVE R TO R-E
           DISPLAY R-E.
           EXIT PROGRAM.
       END PROGRAM SEQ1.
      *>--- test
      *> id: pb5924-clause-sequence-refused-85
      *> rules: [1985-SR-IV.2.1-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.2.1 (cite.py: OK): "Clauses must be written in the sequence"
      *> REMAINDER written before GIVING, against DIVIDE format 5's
      *> sequence: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQ2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q PIC 9.
       01 R PIC 9.
       PROCEDURE DIVISION.
       P1.
           DIVIDE 7 INTO 20 REMAINDER R GIVING Q.
           DISPLAY Q.
           STOP RUN.
      *>--- test
      *> id: pb5924-explicit-any-order-legal-85
      *> rules: [1985-SR-IV.2.1-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.2.1 (cite.py: OK): "the clauses may appear in sequences other"
      *> VI.5.3.3 SR2 states the data description clauses after the
      *> data-name may be in any order: VALUE before PIC is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQ5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X VALUE 5 PIC 9.
       01 Y USAGE DISPLAY VALUE "AB" PIC XX.
       01  X-E PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE X TO X-E
           DISPLAY X-E Y.
           EXIT PROGRAM.
       END PROGRAM SEQ5.
      *>--- test
      *> id: pb5924-optional-sequence-legal-85
      *> rules: [1985-SR-IV.2.1-p1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.2.1 (cite.py: OK): "Clauses that are optional must appear"
      *> The optional UPON and WITH NO ADVANCING phrases of DISPLAY in
      *> the printed sequence: accepted, A then B on one line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQ3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CONSOLE IS CON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "A" UPON CON WITH NO ADVANCING.
           DISPLAY "B".
           EXIT PROGRAM.
       END PROGRAM SEQ3.
      *>--- test
      *> id: pb5924-optional-sequence-refused-85
      *> rules: [1985-SR-IV.2.1-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.2.1 (cite.py: OK): "Clauses that are optional must appear"
      *> WITH NO ADVANCING written before UPON, against the DISPLAY
      *> format's sequence: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQ4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CONSOLE IS CON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "A" WITH NO ADVANCING UPON CON.
           DISPLAY "B".
           STOP RUN.
