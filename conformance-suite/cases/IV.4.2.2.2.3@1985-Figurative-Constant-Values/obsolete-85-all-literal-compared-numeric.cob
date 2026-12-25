      *>--- conformance-case
      *> id: obsolete-85-all-literal-compared-numeric
      *> rules: [1985-SR-IV.4.2.2.2.3-L3.2]
      *> accept: [85]
      *> flag: {kind: obsolete, at: [85]}
      *> control: obsolete-85-all-literal-compared-numeric-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.2.3 SRL3.2: "Associating the figurative
      *> constant ALL literal where the length of the literal is
      *> greater than one with a data item that is numeric or numeric
      *> edited is an obsolete feature in Standard COBOL." A constant
      *> is associated with an item also "when the figurative constant
      *> is moved to or compared with another data item"
      *> (§1985:IV.4.2.2.2.3 GRL2.1). In the marked statement it is
      *> compared with the numeric item N; the string has the size of
      *> N, 1212, so the two are equal. The program is legal, runs, and
      *> has the element at the marked line alone.
      *> Fails if the element is reported in a MOVE statement only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 1212.
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF N = ALL "12" DISPLAY "EQ" ELSE DISPLAY "NE".
           STOP RUN.
