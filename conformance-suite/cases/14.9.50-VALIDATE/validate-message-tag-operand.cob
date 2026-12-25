      *>--- conformance-case
      *> id: validate-message-tag-operand
      *> rules: [SR-14.9.50.3-2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: validate-message-tag-refusal-control
      *> requires: [A.3-4, A.4.14]
      *> source-format: fixed
      *>---
      *> ISO 14.9.50.3 SR2: "Identifier-1 shall not reference a data
      *> item of class index, message-tag, object, or pointer." The
      *> marked line breaks it: MT is of class message-tag.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4VALMTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WA PIC X(5) VALUE "ABCDE".
       01 MT USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE
<<             MT.
           DISPLAY "OK".
           STOP RUN.
