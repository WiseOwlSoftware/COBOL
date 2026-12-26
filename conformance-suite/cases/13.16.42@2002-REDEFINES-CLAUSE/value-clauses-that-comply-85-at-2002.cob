      *>--- conformance-case
      *> id: value-clauses-that-comply-85-at-2002
      *> rules: [2002-SR-13.16.42.2-10, 2014-SR-13.18.44.2-9,
      *>    SR-13.18.44.3-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of value-signed-literal-of-an-unsigned-variable-85,
      *> value-with-too-many-digits-for-a-data-item-85,
      *> value-values-are-at-a-data-item-85 and
      *> value-two-levels-below-a-redefines-clause-85: each of those is
      *> this program with one entry changed.
      *> W holds 99, the largest value of its PICTURE; the literal of C5
      *> has no sign; N has the words VALUE IS; no entry below the
      *> REDEFINES clause of B has a VALUE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006VC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9(2) VALUE 99.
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
