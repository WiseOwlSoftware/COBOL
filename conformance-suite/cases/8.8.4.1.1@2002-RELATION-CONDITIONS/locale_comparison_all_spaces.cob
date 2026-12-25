      *>--- conformance-case
      *> id: locale_comparison_all_spaces
      *> rules: [2002-GR-8.8.4.1.1.6.2-p1, 2014-GR-8.8.4.1.1.6.2-p1,
      *>    2002-GR-8.8.4.1.1.8.2-p1, 2014-GR-8.8.4.1.1.8.2-p1]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.6.2 and §2002:8.8.4.1.1.8.2, and the same
      *> clauses of 2014: "trailing spaces are truncated from the
      *> operands except that an operand consisting of all spaces is
      *> truncated to a single space."
      *> Three spaces and one space both become one space and are
      *> equal. AZ and NZ have no occurrence, so their length is
      *> zero: they are not equal to the one space that is left of A3
      *> and N3. If all the spaces were truncated, the operands would
      *> be two zero-length ones, and "Two zero-length operands are
      *> equal."
      *> The comparison is the locale's; L1 is one that gives a single
      *> space another place than no character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCSPC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS LSEQ NLSEQ.
       SPECIAL-NAMES.
           ALPHABET LSEQ IS LOCALE L1
           ALPHABET NLSEQ FOR NATIONAL IS LOCALE L1
           LOCALE L1 IS SUITE-OTHER-LC-COLLATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC 9 VALUE 0.
       01 AZ.
          05 AZ-T PIC X OCCURS 0 TO 5 DEPENDING ON C.
       01 A3 PIC X(3) VALUE SPACES.
       01 A1 PIC X VALUE SPACE.
       01 NZ GROUP-USAGE NATIONAL.
          05 NZ-T PIC N OCCURS 0 TO 5 DEPENDING ON C.
       01 N3 PIC N(3) VALUE SPACES.
       01 N1 PIC N VALUE SPACE.
       PROCEDURE DIVISION.
       M-P.
           IF A3 = A1
               DISPLAY "THREE SPACES = ONE"
           ELSE
               DISPLAY "THREE SPACES NOT = ONE"
           END-IF
           IF AZ = A3
               DISPLAY "SPACES = NOTHING"
           ELSE
               DISPLAY "SPACES NOT = NOTHING"
           END-IF
           IF N3 = N1
               DISPLAY "NATIONAL THREE SPACES = ONE"
           ELSE
               DISPLAY "NATIONAL THREE SPACES NOT = ONE"
           END-IF
           IF NZ = N3
               DISPLAY "NATIONAL SPACES = NOTHING"
           ELSE
               DISPLAY "NATIONAL SPACES NOT = NOTHING"
           END-IF
           STOP RUN.
