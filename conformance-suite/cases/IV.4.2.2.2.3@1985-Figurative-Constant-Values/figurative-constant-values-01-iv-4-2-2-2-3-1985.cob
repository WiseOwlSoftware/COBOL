      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb7005_all_literal_opposite_literal_85
      *> rules: [1985-GR-IV.4.2.2.2.3-L2.3]
      *> accept: [85]
      *>---
      *> kb/Work PB7005 - ALL literal opposite a literal at 1985.
      *> §1985:IV.4.2.2.2.3 GRL2.3 (cite.py: OK): "When the figurative
      *> constant ALL literal is not associated with another data
      *> item, the length of the string is the length of the literal."
      *> A literal is not a data item (GRL2.1 repeats a figurative
      *> constant only to "the associated data item"), so ALL "AB"
      *> opposite "ABAB" is the two characters "AB", and the shorter
      *> operand is padded with spaces: "AB  " is not "ABAB".
      *> Derivation: E1 selects WHEN "AB" (the subject is "AB", not
      *> "ABAB"); F1 and F2 NE; F3 EQ (the same two characters);
      *> F4 EQ (W1 is a data item, ALL "AB" repeats to its four
      *> positions); F5 NE ("ABAB" against one space).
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
           IF "ABAB" = ALL "AB" DISPLAY "F1 EQ" ELSE DISPLAY "F1 NE".
           IF ALL "AB" = "ABAB" DISPLAY "F2 EQ" ELSE DISPLAY "F2 NE".
           IF "AB" = ALL "AB" DISPLAY "F3 EQ" ELSE DISPLAY "F3 NE".
           IF W1 = ALL "AB" DISPLAY "F4 EQ" ELSE DISPLAY "F4 NE".
           IF "ABAB" = SPACE DISPLAY "F5 EQ" ELSE DISPLAY "F5 NE".
           EXIT PROGRAM.
       END PROGRAM PB7005A.
