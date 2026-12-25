      *>--- conformance-case
      *> id: type-one-item-against-two
      *> rules: [GR-8.5.3.1-p6, 2014-GR-8.5.3-p6, 2002-GR-8.5.3-p6,
      *>    SR-14.8.2.2-p2, 2014-SR-14.8.1.1-p2, 2002-SR-14.7.1.1-p2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "Both type
      *>    declarations and the CALL are in the source text"}
      *> control: one_type_in_a_program_and_its_contained_program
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
      *> alone: the last three characters are one item of three
      *> characters in one and two items in the other.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETYP8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05  A PIC X(3).
           05  B PIC ZZ9.
           05  C PIC X(3).
           05  D PIC S9(3) SIGN IS TRAILING SEPARATE.
           05  E PIC 9(4) USAGE COMPUTATIONAL.
           05  F PIC X.
           05  H PIC X(3).
       01  X TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO A OF X
<<         CALL "ETYP8S" AS NESTED USING X
           DISPLAY A OF X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETYP8S.
       DATA DIVISION.
       LINKAGE SECTION.
       01  T TYPEDEF STRONG.
           05  A PIC X(3).
           05  B PIC ZZ9.
           05  C PIC X(3).
           05  D PIC S9(3) SIGN IS TRAILING SEPARATE.
           05  E PIC 9(4) USAGE COMPUTATIONAL.
           05  F PIC X.
           05  H1 PIC X.
           05  H2 PIC XX.
       01  P TYPE T.
       PROCEDURE DIVISION USING P.
       MAIN-P.
           DISPLAY A OF P
           MOVE "XYZ" TO A OF P
           GOBACK.
       END PROGRAM ETYP8S.
       END PROGRAM ETYP8.
