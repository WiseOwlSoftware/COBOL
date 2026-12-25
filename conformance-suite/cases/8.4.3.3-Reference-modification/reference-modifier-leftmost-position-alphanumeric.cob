      *>--- conformance-case
      *> id: reference-modifier-leftmost-position-alphanumeric
      *> rules: [1985-SR-IV.4.3.8.4.3-2, 2002-SR-8.4.2.3.2-4,
      *>    2014-SR-8.4.2.3.2-4, SR-8.4.3.3.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: reference-modifier-leftmost-position-alphanumeric-control
      *>---
      *> §2023:8.4.3.3.3 SR4: "Leftmost-position and length shall be
      *> arithmetic expressions." The leftmost position on the marked
      *> line is an alphanumeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFLEFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XE PIC X(4) VALUE "0002".
       01 N PIC 9(4) VALUE 2.
       01 W PIC X(5) VALUE "ABCDE".
       01 R PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE W(XE:2) TO R.
           DISPLAY R.
           STOP RUN.
