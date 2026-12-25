      *>--- conformance-case
      *> id: pb5859-inspect-tallying-refmod-counter
      *> rules: [1985-SR-VI.6.18.3-6]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5859-inspect-tallying-whole-counter
      *> source-format: fixed
      *>---
      *> §1985:VI.6.18.3 SR6 (cite.py --check: OK): "Identifier-2 must
      *> reference an elementary numeric data item". A reference
      *> modification of a numeric item creates a data item of class
      *> and category alphanumeric (§1985:IV.4.3.8.4.4 GR5, cite.py
      *> --check: OK), so N1 (1:2) is no elementary numeric data item
      *> and may not be the counter. The control names N1 whole. Fails
      *> if the marked line is accepted in silence, as by a compiler
      *> that looks at the description of N1 and not at the reference
      *> modification (kb/Work PB5859).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5859A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(7) VALUE "AAXAAYA".
       01 N1 PIC 9(4) VALUE 1234.
       01  N1-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P1.
<<         INSPECT X TALLYING N1 (1:2) FOR ALL "A".
           MOVE N1 TO N1-E
           DISPLAY N1-E.
           STOP RUN.
