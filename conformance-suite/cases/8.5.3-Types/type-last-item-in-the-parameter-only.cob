      *>--- conformance-case
      *> id: type-last-item-in-the-parameter-only
      *> rules: [GR-8.5.3.1-p6, 2014-GR-8.5.3-p6, 2002-GR-8.5.3-p6,
      *>    SR-14.8.2.2-p2, 2014-SR-14.8.1.1-p2, 2002-SR-14.7.1.1-p2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "Both type
      *>    declarations and the CALL are in the source text"}
      *> control: one_type_in_a_program_and_its_contained_program
      *> source-format: fixed
      *>---
      *> §2002:8.5.3, §2014:8.5.3, §2023:8.5.3.1: two type
      *> declarations are equivalent when "for each elementary item in
      *> one type declaration there is a corresponding elementary item
      *> in the other type declaration".
      *> The two T are alike down to the item H. T of the contained program
      *> alone has one more item after it, J, to which no item of the
      *> other T corresponds. So the argument and the formal parameter
      *> are not of the same type, as §2023:14.8.2.2, §2014:14.8.1.1
      *> and §2002:14.7.1.1 require.
      *> Fails if the items are compared in pairs up to the end of the
      *> shorter declaration, or only from the other side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETYPM.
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
<<         CALL "ETYPMS" AS NESTED USING X
           DISPLAY A OF X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETYPMS.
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
           05  J PIC X.
       01  P TYPE T.
       PROCEDURE DIVISION USING P.
       MAIN-P.
           DISPLAY A OF P
           MOVE "XYZ" TO A OF P
           GOBACK.
       END PROGRAM ETYPMS.
       END PROGRAM ETYPM.
