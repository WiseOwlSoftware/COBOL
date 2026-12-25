      *>--- conformance-case
      *> id: boolean-item-in-a-general-relation
      *> rules: [SR-8.8.4.2.3-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: boolean-item-in-a-general-relation-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLREL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1 USAGE DISPLAY VALUE B"1".
       01 X PIC X VALUE "1".
       PROCEDURE DIVISION.
<<         IF B = X
               DISPLAY "EQUAL"
           END-IF
           STOP RUN.
