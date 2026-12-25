      *>--- conformance-case
      *> id: alphabetic-upper-test-of-a-binary-item
      *> rules: [2002-SR-8.8.4.1.3.2-3, 2014-SR-8.8.4.1.3.2-3,
      *>    SR-8.8.4.4.3-3, 2002-SR-8.8.4.1.3.2-5,
      *>    2014-SR-8.8.4.1.3.2-4, SR-8.8.4.4.3-4]
      *> requires: [A.3-15]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: alphabetic-upper-test-of-a-binary-item-control
      *>---
      *> §2002:8.8.4.1.3.2 SR3: "If the NUMERIC phrase is not specified,
      *> identifier-1 shall reference a data item whose usage is display
      *> or national." N is binary. An item of such a usage is numeric
      *> or boolean, so SR5, which names this phrase, forbids it too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSBINU.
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
<<         IF N IS ALPHABETIC-UPPER DISPLAY "T" END-IF
           STOP RUN.
