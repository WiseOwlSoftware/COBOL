      *>--- conformance-case
      *> id: value-with-too-many-digits-for-a-data-item-85
      *> rules: [1985-SR-VI.5.15.3-3]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the entry is in the text"}
      *> control: value-clauses-that-comply-85
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.3 SR3: "All numeric literals in a VALUE clause of
      *> an item must have a value which is within the range of values
      *> indicated by the PICTURE clause, and must not have a value
      *> which would require truncation of nonzero digits." The PICTURE
      *> of W has two digits and the literal three.
      *> Fails if the compiler checks the literals of condition-names
      *> only, or drops the first digit in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006VR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC 9(2) VALUE 123.
       01  C1 PIC 9 VALUE 5.
           88  C5 VALUE 5.
       01  N PIC 9 VALUE IS 5.
       01  A PIC X(4).
       01  B REDEFINES A.
           05  B1.
               10  B2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "WXYZ" TO A.
           IF C5 DISPLAY "C5".
           IF W = 99 AND N = 5 DISPLAY "W N".
           DISPLAY B2.
           STOP RUN.
