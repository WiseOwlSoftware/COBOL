      *>--- conformance-case
      *> id: type-strong-phrase-in-the-parameter-only
      *> rules: [GR-8.5.3.1-p6, SR-14.8.2.2-p2, GR-8.5.3.1-p1]
      *> flag: {kind: syntax, at: {from: 2023}, why: "Both type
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
      *> alone: the STRONG phrase ("both have the same presence or
      *> absence of the EXTERNAL clause and the STRONG phrase",
      *> §2023:8.5.3.1; §2002 and §2014 do not ask it).
      *> The phrase stands in the declaration of the formal parameter,
      *> and the argument is weakly typed (type-strong-phrase-differs
      *> has the reverse). Fails if the types are compared only when
      *> the argument is strongly typed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETYP10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF.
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
<<         CALL "ETYP10S" AS NESTED USING X
           DISPLAY A OF X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETYP10S.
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
       END PROGRAM ETYP10S.
       END PROGRAM ETYP10.
