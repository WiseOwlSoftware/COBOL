      *>--- conformance-case
      *> id: pb8190-strong-type-occurs-argument
      *> rules: [GR-8.5.3.1-p6, 2002-GR-8.5.3-p6, 2014-GR-8.5.3-p6]
      *> source-format: fixed
      *>---
      *> kb/Work PB8190. The REC-T of the caller has one item F, the
      *> REC-T of the called program three, at characters 1, 3 and 5.
      *> The second and third have no corresponding item, so the two
      *> declarations of one name are not equivalent (2002 and 2014
      *> 8.5.3, 2023 8.5.3.1) and the argument is not of the formal
      *> parameter's type (2002 14.7.1.1, 2014 14.8.1.1, 2023 14.8.2.2).
      *> Accepted, the called program stores past its argument. The
      *> conforming twin is pb8190_strong_type_occurrences_are_items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8190A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-T IS TYPEDEF STRONG.
           05  G.
               10  F PIC X(2).
       01  R TYPE REC-T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO F OF R.
           CALL "PB8190B" AS NESTED USING R.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8190B.
       DATA DIVISION.
       LINKAGE SECTION.
       01  REC-T IS TYPEDEF STRONG.
           05  G OCCURS 3.
               10  F PIC X(2).
       01  P TYPE REC-T.
       PROCEDURE DIVISION USING P.
       SUB-PARA.
           MOVE "ZZ" TO F OF P (3).
           GOBACK.
       END PROGRAM PB8190B.
       END PROGRAM PB8190A.
