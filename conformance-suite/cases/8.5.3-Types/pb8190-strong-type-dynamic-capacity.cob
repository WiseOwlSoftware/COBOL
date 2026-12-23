      *>--- conformance-case
      *> id: pb8190-strong-type-dynamic-capacity
      *> rules: [GR-8.5.3.1-p6, 2014-GR-8.5.3-p6]
      *> source-format: fixed
      *>---
      *> kb/Work PB8190. A dynamic-capacity table's "physical and
      *> logical capacities may vary during execution" (2014 8.5.1.6.3),
      *> so the items of the one REC-T are not the two items of the
      *> other, and the two are not equivalent (2014 8.5.3, 2023
      *> 8.5.3.1): neither a MOVE nor a CALL may cross them. The legal
      *> twin of the CALL, both sides dynamic, is
      *> pb8190_strong_type_dynamic_capacity.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8190I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-T IS TYPEDEF STRONG.
           05  G OCCURS DYNAMIC FROM 1.
               10  F PIC X(2).
       01  R TYPE REC-T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO F OF R (1).
           CALL "PB8190J" AS NESTED USING R.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8190J.
       DATA DIVISION.
       LINKAGE SECTION.
       01  REC-T IS TYPEDEF STRONG.
           05  G.
               10  F PIC X(2).
       01  P TYPE REC-T.
       PROCEDURE DIVISION USING P.
       SUB-PARA.
           DISPLAY F OF P.
           GOBACK.
       END PROGRAM PB8190J.
       END PROGRAM PB8190I.
