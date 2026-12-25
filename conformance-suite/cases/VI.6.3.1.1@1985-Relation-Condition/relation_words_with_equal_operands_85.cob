      *>--- conformance-case
      *> id: relation_words_with_equal_operands_85
      *> rules: [1985-GR-VI.6.3.1.1-T1.1, 1985-GR-VI.6.3.1.1-T1.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1, Table 1: "IS [NOT] GREATER THAN" is "Greater
      *> than or not greater than" and "IS [NOT] LESS THAN" is "Less
      *> than or not less than". A and C are both 5: neither is greater
      *> or less than the other, so NOT GREATER and NOT LESS are true
      *> and LESS is false. B is 3, so B LESS A is true. E1 fails if NOT
      *> GREATER means less, E2 if LESS means less or equal, E3 if NOT
      *> LESS means greater, E4 if LESS without THAN is refused or never
      *> true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELEQWD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 5.
       01  B PIC 9 VALUE 3.
       01  C PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       P1.
           IF A NOT GREATER C DISPLAY "E1 T" ELSE DISPLAY "E1 F".
           IF A LESS C DISPLAY "E2 T" ELSE DISPLAY "E2 F".
           IF A NOT LESS C DISPLAY "E3 T" ELSE DISPLAY "E3 F".
           IF B LESS A DISPLAY "E4 T" ELSE DISPLAY "E4 F".
           STOP RUN.
