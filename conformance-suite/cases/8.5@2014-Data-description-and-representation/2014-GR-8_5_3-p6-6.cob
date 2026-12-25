      *>--- conformance-case
      *> id: 2014-GR-8_5_3-p6-6
      *> rules: [GR-8.5.3.1-p6, 2014-GR-8.5.3-p6, 2002-GR-8.5.3-p6,
      *>    SR-14.8.2.2-p2, 2014-SR-14.8.1.1-p2, 2002-SR-14.7.1.1-p2,
      *>    GR-8.5.3.1-p1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "Both type
      *>    declarations and the CALL are in the source text"}
      *> control: one_type_in_a_program_and_its_contained_program
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.2 (§2014:14.8.1.1, §2002:14.7.1.1): "If either
      *> the formal parameter or the corresponding argument is a
      *> strongly-typed group item, both shall be of the same type."
      *> §2023:8.5.3.1 (§2014:8.5.3, §2002:8.5.3): two type
      *> declarations are equivalent when they have the same type-name
      *> and each elementary item of one has "a corresponding
      *> elementary item in the other type declaration", at the same
      *> position, of the same length and with the same clauses.
      *> On the marked line the two declarations of T differ in this
      *> alone: the USAGE clause of E, the last item, so no other item
      *> has another position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETYP6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05  A PIC X(3).
           05  B PIC ZZ9.
           05  C PIC X(3).
           05  D PIC S9(3) SIGN IS TRAILING SEPARATE.
           05  F PIC X.
           05  H PIC X(3).
           05  E PIC 9(2) USAGE PACKED-DECIMAL.
       01  X TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO A OF X
<<         CALL "ETYP6S" AS NESTED USING X
           DISPLAY A OF X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETYP6S.
       DATA DIVISION.
       LINKAGE SECTION.
       01  T TYPEDEF STRONG.
           05  A PIC X(3).
           05  B PIC ZZ9.
           05  C PIC X(3).
           05  D PIC S9(3) SIGN IS TRAILING SEPARATE.
           05  F PIC X.
           05  H PIC X(3).
           05  E PIC 9(2) USAGE DISPLAY.
       01  P TYPE T.
       PROCEDURE DIVISION USING P.
       MAIN-P.
           DISPLAY A OF P
           MOVE "XYZ" TO A OF P
           GOBACK.
       END PROGRAM ETYP6S.
       END PROGRAM ETYP6.
