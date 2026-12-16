      *>--- conformance-case
      *> id: pb7005_all_literal_opposite_literal_85
      *> rules: [1985-GR-IV.4.2.2.2.3-L2.3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7005 - ALL literal opposite a literal at 1985.
      *> §1985:IV.4.2.2.2.3 GRL2.3 (cite.py: OK): "When the figurative
      *> constant ALL literal is not associated with another data
      *> item, the length of the string is the length of the literal."
      *> A literal is not a data item (GRL2.1 repeats a figurative
      *> constant only to "the associated data item"), so ALL "AB"
      *> opposite "ABAB" is the two characters "AB", and the shorter
      *> operand is padded with spaces: "AB  " is not "ABAB".
      *> §1985:VI.6.3.1.1 (cite.py: OK): "The relation condition must
      *> contain at least one reference to a variable", so a relation
      *> condition of literals only is not written; the EVALUATE
      *> compares by §1985:VI.6.13.4 GR1b the value of the literal.
      *> Derivation: E1 selects WHEN "AB" (the subject is "AB", not
      *> "ABAB"); F4 EQ (W1 is a data item, ALL "AB" repeats to its
      *> four positions).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7005A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC X(4) VALUE "ABAB".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE ALL "AB"
               WHEN "ABAB" DISPLAY "E1 ABAB"
               WHEN "AB"   DISPLAY "E1 AB"
               WHEN OTHER  DISPLAY "E1 OTHER"
           END-EVALUATE.
           IF W1 = ALL "AB" DISPLAY "F4 EQ" ELSE DISPLAY "F4 NE".
           STOP RUN.
