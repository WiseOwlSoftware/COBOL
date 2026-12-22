      *>--- conformance-case
      *> id: pb7882-call-returning-index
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
       PROGRAM-ID. PB7882CR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 5 TIMES INDEXED BY I.
       01  P USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET I TO 3
           SET P TO I
           CALL "PB7882X" RETURNING P
           STOP RUN.
