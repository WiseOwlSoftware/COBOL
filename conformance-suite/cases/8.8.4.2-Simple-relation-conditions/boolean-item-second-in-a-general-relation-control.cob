      *>--- conformance-case
      *> id: boolean-item-second-in-a-general-relation-control
      *> rules: [SR-8.8.4.2.3-2]
      *> source-format: fixed
      *> accept: {from: 2002}
      *>---
      *> The control of boolean-item-second-in-a-general-relation: the
      *> second identifier is alphanumeric too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLREL2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC X VALUE "1".
       01 X PIC X VALUE "1".
       PROCEDURE DIVISION.
           IF X = B
               DISPLAY "EQUAL"
           END-IF
           STOP RUN.
