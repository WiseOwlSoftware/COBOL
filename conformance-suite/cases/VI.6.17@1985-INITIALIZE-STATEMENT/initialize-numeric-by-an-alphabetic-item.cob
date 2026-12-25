      *>--- conformance-case
      *> id: initialize-numeric-by-an-alphabetic-item
      *> rules: [1985-SR-VI.6.17.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: initialize-numeric-by-an-alphabetic-item-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.17.3 SR2: "Each category stated in the REPLACING
      *> phrase must be a permissible category as a receiving operand in
      *> a MOVE statement where the corresponding data item referenced
      *> by identifier-2 or literal-1 is used as the sending operand."
      *> Identifier-2 is an alphabetic data item, and "an alphabetic
      *> data item must not be moved to a numeric or numeric edited data
      *> item" (§1985:VI.6.19.4 GR3a). In the control it is numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITNAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  N PIC 9(3) VALUE 7.
           05  X PIC X(3) VALUE "XYZ".
       01  S PIC A(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INITIALIZE G REPLACING NUMERIC DATA BY S.
           DISPLAY G.
           STOP RUN.
