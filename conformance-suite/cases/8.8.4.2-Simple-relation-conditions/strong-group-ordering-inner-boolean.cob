      *>--- conformance-case
      *> id: strong-group-ordering-inner-boolean
      *> rules: [2002-SR-8.8.4.1.1.2-4, 2014-SR-8.8.4.1.1.2-4,
      *>    SR-8.8.4.2.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong-group-ordering-inner-boolean-control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.3 SR4 (§2002:8.8.4.1.1.2 SR4, §2014:8.8.4.1.1.2
      *> SR4): strongly-typed group items that contain elementary
      *> items of class boolean "may be compared only for equality or
      *> inequality". A and B contain BL, of class boolean, in the
      *> group G within them, and the marked relation has the operator
      *> <. Fails if only the items directly under level 1 are
      *> examined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRINB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-G TYPEDEF STRONG.
           05  N PIC 9.
           05  G.
               10  BL PIC 1(4).
       01  A TYPE T-G.
       01  B TYPE T-G.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO N OF A N OF B
           MOVE B"0101" TO BL OF A BL OF B
<<         IF A < B
               DISPLAY "RELATION TRUE"
           ELSE
               DISPLAY "RELATION FALSE"
           END-IF
           STOP RUN.
