      *>--- conformance-case
      *> id: obsolete-85-all-literal-value-edited
      *> rules: [1985-SR-IV.4.2.2.2.3-L3.2]
      *> accept: [85]
      *> flag: {kind: obsolete, at: [85]}
      *> control: obsolete-85-all-literal-value-edited-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.2.3 SRL3.2: "Associating the figurative
      *> constant ALL literal where the length of the literal is
      *> greater than one with a data item that is numeric or numeric
      *> edited is an obsolete feature in Standard COBOL." The marked
      *> entry has the constant in the VALUE clause of a numeric edited
      *> item; the string has the size of the item, 1212
      *> (§1985:IV.4.2.2.2.3 GRL2.1). The program is legal, runs, and
      *> has the element at the marked line alone.
      *> Fails if the element is reported in the Procedure Division
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC ZZ99 VALUE ALL "12".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A.
           STOP RUN.
