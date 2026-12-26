      *>--- conformance-case
      *> id: in-arithmetic-range-of-a-numeric-edited-item
      *> rules: [2014-SR-8.8.4.1.3.2-6, SR-8.8.4.4.3-6]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: in-arithmetic-range-of-a-numeric-edited-item-control
      *>---
      *> §2014:8.8.4.1.3.2 SR6: "If the FARTHEST-FROM-ZERO,
      *> IN-ARITHMETIC-RANGE, or NEAREST-TO-ZERO phrase is specified,
      *> the category of the data item referenced by identifier-1 shall
      *> be numeric." §2023:8.8.4.4.3 SR6 has the same rule. The
      *> category of X, PIC ZZ9, is numeric-edited. Fails if a picture
      *> that takes numbers is enough.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSINED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC ZZ9 VALUE "123".
       01  N PIC 9(3) VALUE 123.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF X IS IN-ARITHMETIC-RANGE DISPLAY "T" END-IF
           STOP RUN.
