      *>--- conformance-case
      *> id: pb3568-validate-pointer-operand
      *> rules: [SR-14.9.50.3-2, 2014-SR-14.9.46.2-2,
      *>     2002-SR-14.8.46.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: validate-operand-class-refusal-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> ISO 14.9.50.3 SR2: "Identifier-1 shall not reference a data
      *> item of class index, message-tag, object, or pointer." The
      *> marked line breaks it: WP is of class pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3568D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WA PIC X(5) VALUE "ABCDE".
       01 WI USAGE INDEX.
       01 WO USAGE OBJECT REFERENCE.
       01 WP USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE
<<             WP.
           DISPLAY "OK".
           STOP RUN.
