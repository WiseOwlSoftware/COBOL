      *>--- conformance-case
      *> id: subscript-literal-that-is-a-signed-zero
      *> rules: [1985-SR-IV.4.3.8.2.3-6]
      *> flag: {kind: syntax, at: [85]}
      *> control: subscript-literal-that-is-negative-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.2.3 SR6: "Integer-1 may be signed and, if
      *> signed, it must be positive." The literal +0 is signed and not
      *> positive.
      *> A compiler that refuses the minus sign alone fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBZER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           02  E PIC X OCCURS 3 VALUE "A".
       01  X PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE E (+0) TO X.
           DISPLAY "OK".
           STOP RUN.
