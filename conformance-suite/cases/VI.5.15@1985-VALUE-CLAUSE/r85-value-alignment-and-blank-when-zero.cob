      *>--- conformance-case
      *> id: r85-value-alignment-and-blank-when-zero
      *> rules: [1985-GR-VI.5.15.4-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.4 GR1a: "If the literal defines the value of a
      *> working storage item, the literal is aligned in the data item
      *> according to the standard alignment rules": 12.3 in 9(3)V99 is
      *> 012.30, by its decimal point.
      *> GR1c: "Initialization is not affected by any BLANK WHEN ZERO
      *> or JUSTIFIED clause that may be specified." E starts as its
      *> literal "  0" and J as "AB" and a space; a MOVE to each does
      *> apply the clause: ZERO makes E spaces, "AB" goes to the right
      *> in J.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85VALA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3)V99 VALUE 12.3.
       01  NE PIC ZZ9.99.
       01  E PIC ZZ9 BLANK WHEN ZERO VALUE "  0".
       01  J PIC X(3) JUSTIFIED RIGHT VALUE "AB".
       PROCEDURE DIVISION.
       P1.
           MOVE N TO NE.
           DISPLAY "[" NE "][" E "][" J "]".
           MOVE ZERO TO E.
           MOVE "AB" TO J.
           DISPLAY "[" E "][" J "]".
           STOP RUN.
