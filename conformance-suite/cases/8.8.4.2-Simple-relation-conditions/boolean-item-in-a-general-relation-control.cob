      *>--- conformance-case
      *> id: boolean-item-in-a-general-relation-control
      *> rules: [SR-8.8.4.2.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> boolean-item-in-a-general-relation:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLREL-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC X VALUE "1".
       01 X PIC X VALUE "1".
       PROCEDURE DIVISION.
           IF B = X
               DISPLAY "EQUAL"
           END-IF
           STOP RUN.
