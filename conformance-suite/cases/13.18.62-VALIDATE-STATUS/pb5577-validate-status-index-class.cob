      *>--- conformance-case
      *> id: pb5577-validate-status-index-class
      *> rules: [SR-13.18.62.3-6, 2014-SR-13.18.62.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.62.3 SR6: "Identifier-2 shall not be of class
      *> index, message-tag, object, or pointer." X is an index data
      *> item. (kb/Work PB5577)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSINDEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 9.
          05 X USAGE INDEX.
       01 M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR X.
       PROCEDURE DIVISION.
           VALIDATE REC
           STOP RUN.
