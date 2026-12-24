      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-14-legal
      *> rules: [SR-13.18.63.3-18, 2002-SR-13.16.61.2-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR14 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.63.3 SR18 keeps the rule: ELT has an OCCURS clause.
      *> Fails if the clause is refused or an element has another
      *> literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELT PIC X OCCURS 3 TIMES
               VALUE "A" "B" "C" FROM (1).
       PROCEDURE DIVISION.
           DISPLAY TBL
           DISPLAY ELT (2)
           STOP RUN.
