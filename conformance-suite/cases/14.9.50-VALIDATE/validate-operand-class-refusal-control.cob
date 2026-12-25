      *>--- conformance-case
      *> id: validate-operand-class-refusal-control
      *> rules: [SR-14.9.50.3-2, 2014-SR-14.9.46.2-2,
      *>     2002-SR-14.8.46.2-2]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The legal twin of a VALIDATE operand of class index, object or
      *> pointer (ISO 14.9.50.3 SR2): an alphanumeric item. The operand
      *> stands on a line of its own, so that at 2023, where the
      *> statement is obsolete, a remark about the statement is not one
      *> about the operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4VALC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WA PIC X(5) VALUE "ABCDE".
       01 WI USAGE INDEX.
       01 WO USAGE OBJECT REFERENCE.
       01 WP USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE
               WA.
           DISPLAY "OK".
           STOP RUN.
