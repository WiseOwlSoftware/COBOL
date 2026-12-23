      *>--- conformance-case
      *> id: pb7882-function-returning-index
      *> rules: [SR-13.18.60.3-10, 2014-SR-13.18.60.2-10,
      *>     2002-SR-13.16.58.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7882 - ISO 2023:13.18.60.3 SR10 (2014:13.18.60.2 SR10,
      *> 2002:13.16.58.2 SR9): "An index data item may be referenced
      *> explicitly only in" a list of places that has the USING phrase of
      *> a procedure division header and of a CALL or INVOKE statement, and
      *> not their RETURNING phrase.
      *> Control: pb7882_index_using_phrases.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7882FR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 5 TIMES INDEXED BY I.
       LINKAGE SECTION.
       01  A USAGE INDEX.
       PROCEDURE DIVISION RETURNING A.
       MAIN-PARA.
           SET I TO 3
           SET A TO I
           GOBACK.
       END FUNCTION PB7882FR.
