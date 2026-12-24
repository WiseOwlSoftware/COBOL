      *>--- conformance-case
      *> id: lower_case_locale_keyword_two_locales
      *> rules: [DOC-A.4.9-6, DOC-A.4.9-13, 2014-DOC-A.4.8-6,
      *>    2014-DOC-A.4.8-13]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:A.4.9 items 6 and 13: the LOCALE keyword of LOWER-CASE
      *> and of UPPER-CASE. The harness promises that the two locales
      *> map the basic letters in two ways, both in UPPER-CASE and in
      *> LOWER-CASE, so the results with L1 and with L2 differ, and
      *> the one of L2 is the same whatever locale is current.
      *> The letters are the locales' and are not shown.
      *> Fails if a form is refused or the argument is not used.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOWLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-CTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LETTERS PIC X(52) VALUE
           "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz".
       01 A PIC X(80).
       01 B PIC X(80).
       01 C PIC X(80).
       PROCEDURE DIVISION.
       MAIN-P.
           SET LOCALE LC_CTYPE TO L2
           MOVE FUNCTION LOWER-CASE(LETTERS LOCALE L1) TO A
           MOVE FUNCTION LOWER-CASE(LETTERS LOCALE L2) TO B
           SET LOCALE LC_CTYPE TO L1
           MOVE FUNCTION LOWER-CASE(LETTERS LOCALE L2) TO C
           IF A NOT = B DISPLAY "LOWER DIFFERS"
           ELSE DISPLAY "LOWER AGREES" END-IF
           IF C = B DISPLAY "LOWER BY THE LOCALE NAMED"
           ELSE DISPLAY "LOWER BY ANOTHER LOCALE" END-IF
           MOVE FUNCTION UPPER-CASE(LETTERS LOCALE L1) TO A
           MOVE FUNCTION UPPER-CASE(LETTERS LOCALE L2) TO B
           SET LOCALE LC_CTYPE TO L2
           MOVE FUNCTION UPPER-CASE(LETTERS LOCALE L2) TO C
           IF A NOT = B DISPLAY "UPPER DIFFERS"
           ELSE DISPLAY "UPPER AGREES" END-IF
           IF C = B DISPLAY "UPPER BY THE LOCALE NAMED"
           ELSE DISPLAY "UPPER BY ANOTHER LOCALE" END-IF
           STOP RUN.
