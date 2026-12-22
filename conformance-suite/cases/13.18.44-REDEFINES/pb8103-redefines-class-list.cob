      *>--- conformance-case
      *> id: pb8103-redefines-class-list
      *> rules: [SR-13.18.44.3-12, 2002-SR-13.16.42.2-13, 2014-SR-13.18.44.2-12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> 2002:13.16.42.2 SR13 and 2014:13.18.44.2 SR12: "The REDEFINES
      *> clause shall not be specified for a data item of class object or
      *> pointer or a strongly-typed group item." Class message-tag is
      *> COBOL-2023's (kb/Work PB8103).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8103T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(8).
       01 P REDEFINES X USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
