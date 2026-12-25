      *>--- conformance-case
      *> id: validate-message-tag-refusal-control
      *> rules: [SR-14.9.50.3-2]
      *> accept: {from: 2023}
      *> requires: [A.3-4, A.4.14]
      *> source-format: fixed
      *>---
      *> The legal twin of a VALIDATE operand of class message-tag (ISO
      *> 14.9.50.3 SR2): an alphanumeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4VALMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WA PIC X(5) VALUE "ABCDE".
       01 MT USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE
<<             WA.
           DISPLAY "OK".
           STOP RUN.
