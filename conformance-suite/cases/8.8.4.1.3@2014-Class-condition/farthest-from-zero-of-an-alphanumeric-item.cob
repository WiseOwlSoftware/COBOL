      *>--- conformance-case
      *> id: farthest-from-zero-of-an-alphanumeric-item
      *> rules: [2014-SR-8.8.4.1.3.2-6, SR-8.8.4.4.3-6]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: farthest-from-zero-of-an-alphanumeric-item-control
      *>---
      *> §2014:8.8.4.1.3.2 SR6: "If the FARTHEST-FROM-ZERO,
      *> IN-ARITHMETIC-RANGE, or NEAREST-TO-ZERO phrase is specified,
      *> the category of the data item referenced by identifier-1 shall
      *> be numeric." X is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSFARX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(3) VALUE "999".
       01  N PIC 9(3) VALUE 999.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF X IS FARTHEST-FROM-ZERO DISPLAY "T" END-IF
           STOP RUN.
