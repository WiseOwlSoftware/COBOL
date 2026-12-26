      *>--- conformance-case
      *> id: boolean_compute_stores_one_value
      *> rules: [GR-14.9.8.4-3, 2014-GR-14.9.7.3-3, 2002-GR-14.8.7.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.8.4 GR3 (§2014:14.9.7.3 GR3, §2002:14.8.7.3 GR3):
      *> the boolean value of the expression is determined, and the
      *> resulting value is then stored in each receiving item.
      *> A is the first receiving item and the operand of the
      *> expression. B-NOT 1100 is 0011, determined once, so A and C
      *> both hold 0011. Fails if the expression is evaluated anew for
      *> each receiving item: B-NOT of the A just stored gives C 1100.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BCONEVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 1(4) VALUE B"1100".
       01 C PIC 1(4) VALUE B"0101".
       01 E PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE A C = B-NOT A
           MOVE A TO E
           DISPLAY "A " E
           MOVE C TO E
           DISPLAY "C " E
           STOP RUN.
