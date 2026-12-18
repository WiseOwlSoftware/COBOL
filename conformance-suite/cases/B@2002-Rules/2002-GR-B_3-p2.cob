      *>--- conformance-case
      *> id: 2002-GR-B_3-p2
      *> rules: [2002-GR-B.3-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:B.3 p2 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. UNDECIDED: the confirmation pass
      *> asked whether the text decides the outcome: Does this
      *> informative Annex B preamble impose any observable requirement
      *> on a conforming compiler, or does it only classify elements
      *> whose behaviour other clauses or the implementor define? Placed
      *> from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDEPB3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(10) VALUE "DEVICE OK".
       01 WS-NUM  PIC 9(3)  VALUE 123.
       PROCEDURE DIVISION.
           DISPLAY WS-TEXT
           DISPLAY "NUM=" WS-NUM
           STOP RUN.
