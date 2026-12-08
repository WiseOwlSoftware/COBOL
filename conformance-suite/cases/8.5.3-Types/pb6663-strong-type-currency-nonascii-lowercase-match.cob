      *>--- conformance-case
      *> id: pb6663-strong-type-currency-nonascii-lowercase-match
      *> rules: [GR-8.5.3.1-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6663. §2023:8.5.3.1 exception 1: currency symbols
      *> match iff their currency strings are the same. The prototype
      *> writes PIC éé9 with CURRENCY SIGN "$" WITH PICTURE SYMBOL
      *> "é" (a lowercase letter outside the COBOL repertoire, kept as
      *> written at COBOL 2002, kb/Work PB6162); the caller writes
      *> PIC $$9 under the default "$". Both strings are "$", so the
      *> PICTUREs match and the CALL is legal. Callee moves 42 to AMT:
      *> floating insertion over 3 positions gives A=[$42].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6663MS IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "$" WITH PICTURE SYMBOL "é".
       DATA DIVISION.
       LINKAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT         PIC éé9.
       01  L TYPE TC.
       PROCEDURE DIVISION USING L.
       END PROGRAM PB6663MS.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6663M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB6663MS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT         PIC $$9.
       01  A TYPE TC.
       PROCEDURE DIVISION.
           CALL PB6663MS USING A.
           DISPLAY "A=[" A "]".
           STOP RUN.
       END PROGRAM PB6663M.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6663MS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "$" WITH PICTURE SYMBOL "é".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT         PIC éé9.
       LINKAGE SECTION.
       01  L TYPE TC.
       PROCEDURE DIVISION USING L.
           MOVE 42 TO AMT OF L.
           DISPLAY "L=[" L "]".
           GOBACK.
       END PROGRAM PB6663MS.
