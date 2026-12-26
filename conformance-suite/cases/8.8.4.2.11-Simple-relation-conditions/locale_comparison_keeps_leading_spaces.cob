      *>--- conformance-case
      *> id: locale_comparison_keeps_leading_spaces
      *> rules: [2002-GR-8.8.4.1.1.6.2-p1,
      *>    2014-GR-8.8.4.1.1.6.2-p1, 2002-GR-8.8.4.1.1.8.2-p1,
      *>    2014-GR-8.8.4.1.1.8.2-p1, GR-8.8.4.2.7-p4,
      *>    GR-8.8.4.2.11-p1]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.6.2 and §2002:8.8.4.1.1.8.2, the same clauses
      *> of 2014, §2023:8.8.4.2.7 and §2023:8.8.4.2.11: "trailing
      *> spaces are truncated from the operands". Only the trailing
      *> ones: a space and AB does not compare equal to AB, whichever
      *> operand has the space, while AB and two spaces does. The
      *> locale gives a space another place than no character. Fails if
      *> the operands are trimmed at both ends.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28LSP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS LSEQ NLSEQ.
       SPECIAL-NAMES.
           ALPHABET LSEQ IS LOCALE L1
           ALPHABET NLSEQ FOR NATIONAL IS LOCALE L1
           LOCALE L1 IS SUITE-OTHER-LC-COLLATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-LEAD PIC X(3) VALUE " AB".
       01 A-TRAIL PIC X(4) VALUE "AB".
       01 A-BARE PIC X(2) VALUE "AB".
       01 N-LEAD PIC N(3) VALUE N" AB".
       01 N-TRAIL PIC N(4) VALUE N"AB".
       01 N-BARE PIC N(2) VALUE N"AB".
       PROCEDURE DIVISION.
       MAIN-P.
           IF A-LEAD = A-BARE
               DISPLAY "LEADING EQUAL"
           ELSE
               DISPLAY "LEADING UNEQUAL"
           END-IF
           IF A-BARE = A-LEAD
               DISPLAY "SECOND LEADING EQUAL"
           ELSE
               DISPLAY "SECOND LEADING UNEQUAL"
           END-IF
           IF A-BARE = A-TRAIL
               DISPLAY "TRAILING EQUAL"
           ELSE
               DISPLAY "TRAILING UNEQUAL"
           END-IF
           IF N-LEAD = N-BARE
               DISPLAY "NATIONAL LEADING EQUAL"
           ELSE
               DISPLAY "NATIONAL LEADING UNEQUAL"
           END-IF
           IF N-BARE = N-LEAD
               DISPLAY "NATIONAL SECOND LEADING EQUAL"
           ELSE
               DISPLAY "NATIONAL SECOND LEADING UNEQUAL"
           END-IF
           IF N-BARE = N-TRAIL
               DISPLAY "NATIONAL TRAILING EQUAL"
           ELSE
               DISPLAY "NATIONAL TRAILING UNEQUAL"
           END-IF
           STOP RUN.
