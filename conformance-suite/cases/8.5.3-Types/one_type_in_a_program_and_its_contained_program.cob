      *>--- conformance-case
      *> id: one_type_in_a_program_and_its_contained_program
      *> rules: [GR-8.5.3.1-p6, 2014-GR-8.5.3-p6, 2002-GR-8.5.3-p6,
      *>    SR-14.8.2.2-p2, 2014-SR-14.8.1.1-p2, 2002-SR-14.7.1.1-p2]
      *> accept: {from: 2002}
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
      *> T of the program and T of the program it contains are declared
      *> alike, so the CALL is legal and the called program takes and
      *> stores the item A of the argument. The control of the refusals
      *> of two declarations that differ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETYP0.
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
           CALL "ETYP0S" AS NESTED USING X
           DISPLAY A OF X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETYP0S.
       DATA DIVISION.
       LINKAGE SECTION.
       01  T TYPEDEF STRONG.
           05  A PIC X(3).
           05  B PIC ZZ9.
           05  C PIC X(3).
           05  D PIC S9(3) SIGN IS TRAILING SEPARATE.
           05  E PIC 9(4) USAGE COMPUTATIONAL.
           05  F PIC X.
           05  H PIC X(3).
       01  P TYPE T.
       PROCEDURE DIVISION USING P.
       MAIN-P.
           DISPLAY A OF P
           MOVE "XYZ" TO A OF P
           GOBACK.
       END PROGRAM ETYP0S.
       END PROGRAM ETYP0.
