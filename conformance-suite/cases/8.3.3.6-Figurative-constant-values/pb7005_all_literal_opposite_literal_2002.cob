      *>--- conformance-case
      *> id: pb7005_all_literal_opposite_literal_2002
      *> rules: [GR-8.3.3.6.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ALL literal in a relation, from 2002. §2002:8.3.1.2.5.3 GR2b
      *> repeats a figurative constant specified "in association with a
      *> data item, literal, or intermediate result" to the character
      *> positions of the associated operand. Its other operand is a
      *> data item in every relation here, since a figurative constant
      *> is itself a literal and "A relation condition shall contain at
      *> least one reference to an operand that is not a literal"
      *> (§2002:8.8.4.1.1 p5). W1 = W2 = "ABAB", W3 = "AB".
      *> Derivation: F1 and F2 EQ (ALL "AB" repeats to W2's four
      *> positions, "ABAB", on either side of the relation); F3 EQ
      *> (repeated to W3's two positions, "AB"); F4 EQ (the same for
      *> W1); F5 NE (SPACE repeated to four positions is "    ", not
      *> "ABAB").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7005B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC X(4) VALUE "ABAB".
       01  W2 PIC X(4) VALUE "ABAB".
       01  W3 PIC XX   VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
           IF W2 = ALL "AB" DISPLAY "F1 EQ" ELSE DISPLAY "F1 NE".
           IF ALL "AB" = W2 DISPLAY "F2 EQ" ELSE DISPLAY "F2 NE".
           IF W3 = ALL "AB" DISPLAY "F3 EQ" ELSE DISPLAY "F3 NE".
           IF W1 = ALL "AB" DISPLAY "F4 EQ" ELSE DISPLAY "F4 NE".
           IF W2 = SPACE DISPLAY "F5 EQ" ELSE DISPLAY "F5 NE".
           STOP RUN.
