      *>--- conformance-case
      *> id: suite14_national_locale_all_spaces
      *> rules: [2014-GR-8.8.4.1.1.8.2-p1, GR-8.8.4.2.11-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.5, A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:8.8.4.1.1.8.2 (§2023:8.8.4.2.11): "trailing spaces are
      *> truncated from the operands except that an operand consisting
      *> of all spaces is truncated to a single space."
      *> S3 and S1 hold three and one national space; both become one
      *> space and are equal. V has the length zero. It is not equal to
      *> S3; truncated to nothing, S3 would have the length zero too,
      *> and two zero-length operands are equal.
      *> The comparison is the locale's; L1 is one that gives a single
      *> space another place than no character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W7B1B8F3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS LOC-N.
       SPECIAL-NAMES.
           ALPHABET LOC-N FOR NATIONAL IS LOCALE L1
           LOCALE L1 IS SUITE-OTHER-LC-COLLATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S3 PIC N(3) VALUE SPACES.
       01  S1 PIC N VALUE SPACE.
       01  V PIC N DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN-P.
           IF S3 = S1 DISPLAY "EQUAL" ELSE DISPLAY "UNEQUAL" END-IF
           IF V = S3 DISPLAY "EQUAL" ELSE DISPLAY "UNEQUAL" END-IF
           STOP RUN.
