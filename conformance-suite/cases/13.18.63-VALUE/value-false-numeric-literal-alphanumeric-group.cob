      *>--- conformance-case
      *> id: value-false-numeric-literal-alphanumeric-group
      *> rules: [SR-13.18.63.3-4, 2014-SR-13.18.63.2-4,
      *>    2002-SR-13.16.61.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value-false-literal-of-the-class-of-the-item-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR4: "If the item is of category alphabetic,
      *> alphanumeric, or alphanumeric-edited literals in the VALUE
      *> clause shall be alphanumeric literals." (§2002:13.16.61.2 SR4
      *> and §2014:13.18.63.2 SR4 say the same of an item of class
      *> alphanumeric.) A group item that is no bit, national or
      *> strongly typed group is alphanumeric.
      *> Literal-4, of the FALSE phrase, is numeric. A compiler that
      *> checks literal-2 alone, or the FALSE phrase of an elementary
      *> item alone, accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1VF2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
<<         88  G-TEN VALUE "10" WHEN SET TO FALSE 20.
           05  G1-A PIC X(2) VALUE "10".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
