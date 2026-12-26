      *>--- conformance-case
      *> id: national_locale_comparison_truncates_trailing_spaces
      *> rules: [GR-8.8.4.2.11-p1, 2014-GR-8.8.4.1.1.8.2-p1,
      *>    2002-GR-8.8.4.1.1.8.2-p1]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.11 (§2014:8.8.4.1.1.8.2): in a locale-based
      *> comparison "trailing spaces are truncated from the operands".
      *> LONG-N holds AB and four spaces, SHORT-N holds AB. Without the
      *> spaces they have the same characters, so they are equal in
      *> every locale. A comparison that keeps the spaces of the longer
      *> operand finds it greater in a locale that orders the space.
      *> Then LONG-N is the second operand, whose spaces go too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8LTRUN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS LOC-N.
       SPECIAL-NAMES.
           ALPHABET LOC-N FOR NATIONAL IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LONG-N PIC N(6) VALUE N"AB".
       01  SHORT-N PIC N(2) VALUE N"AB".
       PROCEDURE DIVISION.
       MAIN-P.
           IF LONG-N = SHORT-N
             DISPLAY "EQUAL" ELSE DISPLAY "UNEQUAL" END-IF
           IF LONG-N > SHORT-N
             DISPLAY "GREATER" ELSE DISPLAY "NOT GREATER" END-IF
           IF SHORT-N = LONG-N DISPLAY "SECOND EQUAL"
             ELSE DISPLAY "SECOND UNEQUAL" END-IF
           IF SHORT-N < LONG-N DISPLAY "LESS"
             ELSE DISPLAY "NOT LESS" END-IF
           STOP RUN.
