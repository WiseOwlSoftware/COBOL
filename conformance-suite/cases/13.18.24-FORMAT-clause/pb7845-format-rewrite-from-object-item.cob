      *>--- conformance-case
      *> id: pb7845-format-rewrite-from-object-item
      *> rules: [SR-13.18.24.3-3, 2014-SR-13.18.24.2-3, 2002-SR-13.16.22.2-3]
      *> constructs: [format-clause-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2002 13.16.22.2 SR3 (2014 13.18.24.2 SR3, 2023 13.18.24.3 SR3): "Data items of class index, object, and pointer shall not
      *> be specified in a record description entry associated with a file description entry in which a FORMAT clause is
      *> specified or in the data description entry of the identifier specified in a FROM phrase in a REWRITE or WRITE
      *> statement referencing that file description entry" (2023 adds class message-tag).
      *> The record-name form: REWRITE F-REC FROM S, which holds an item of class object.
      *> WiseOwl refuses it with COBOL7342; the conforming control is pb7845_format_from_identifier_control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7845O.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB7845O.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS
           FORMAT CHARACTER DATA.
       01  F-REC PIC X(12).
       WORKING-STORAGE SECTION.
       01  T IS TYPEDEF STRONG.
           05  TA PIC X(4).
           05  TP USAGE OBJECT REFERENCE.
       01  S TYPE T.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F
           REWRITE F-REC FROM S
           CLOSE F
           DISPLAY "W"
           STOP RUN.
