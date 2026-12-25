      *>--- conformance-case
      *> id: alphabetic-upper-test-of-a-binary-item-control
      *> rules: [2002-SR-8.8.4.1.3.2-3, 2014-SR-8.8.4.1.3.2-3,
      *>    SR-8.8.4.4.3-3, 2002-SR-8.8.4.1.3.2-5,
      *>    2014-SR-8.8.4.1.3.2-4, SR-8.8.4.4.3-4]
      *> accept: {from: 2002}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> The control of
      *> alphabetic-upper-test-of-a-binary-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSBINU-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEXD IS "0" THRU "9" "A" THRU "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) USAGE BINARY VALUE 123.
       01  U PIC X(3) VALUE "ABC".
       01  L PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF U IS ALPHABETIC-UPPER DISPLAY "T" END-IF
           STOP RUN.
