      *>--- conformance-case
      *> id: pb7845-format-write-file-from-redefines-with-record
      *> rules: [SR-13.18.24.3-2, 2014-SR-13.18.24.2-2, 2002-SR-13.16.22.2-2]
      *> constructs: [format-clause-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2002 13.16.22.2 SR2 (2014 13.18.24.2 SR2, 2023 13.18.24.3 SR2): "The REDEFINES clause and the RENAMES clause shall not be
      *> specified in a record description entry associated with a file description entry in which a FORMAT clause is
      *> specified or in the data description entry of the identifier specified in a FROM phrase in a REWRITE or WRITE
      *> statement referencing that file description entry."
      *> The file has a record description entry too, and S is not one of its records.
      *> WiseOwl refuses it with COBOL7342; the conforming control is pb7845_format_from_identifier_control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7845E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB7845E.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS
           FORMAT CHARACTER DATA.
       01  F-REC PIC X(12).
       WORKING-STORAGE SECTION.
       01  S.
           05  A PIC X(4).
           05  B REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F
           WRITE FILE F FROM S
           CLOSE F
           DISPLAY "W"
           STOP RUN.
