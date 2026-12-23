      *>--- conformance-case
      *> id: pb8190-strong-type-occurs-move
      *> rules: [GR-8.5.3.1-p6, 2002-GR-8.5.3-p6, 2014-GR-8.5.3-p6]
      *> source-format: fixed
      *>---
      *> kb/Work PB8190. Two REC-T that differ only in the number of
      *> occurrences of a group: the item at character 5 of the one has
      *> no corresponding item in the other, so the two are not
      *> equivalent (2002 and 2014 8.5.3, 2023 8.5.3.1) and the MOVE to
      *> a strongly-typed group has no sending item of the same type
      *> (2002 14.8.24.2 SR2, 2014 14.9.24.2 SR2, 2023 14.9.25.3 SR2).
      *> The conforming twin is
      *> pb8190_strong_type_occurrences_are_items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8190C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-T IS TYPEDEF STRONG.
           05  G OCCURS 3.
               10  F PIC X(2).
       01  R TYPE REC-T IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO F OF R (1).
           CALL "PB8190D" AS NESTED.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8190D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-T IS TYPEDEF STRONG.
           05  G OCCURS 2.
               10  F PIC X(2).
       01  S TYPE REC-T.
       PROCEDURE DIVISION.
       SUB-PARA.
           MOVE R TO S.
           GOBACK.
       END PROGRAM PB8190D.
       END PROGRAM PB8190C.
