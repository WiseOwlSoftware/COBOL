      *>--- conformance-case
      *> id: pb7522-record-depending-subscript-refused-85
      *> rules: [SR-13.18.43.3-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7522 - COBOL-85 admits no subscript on the RECORD
      *> clause's DEPENDING ON data-name: a data-name in a general format
      *> "represents a word which must not be reference-modified,
      *> subscripted, or qualified unless specifically permitted by the
      *> rules of the format", and the RECORD clause's rules permit no
      *> subscript. COBOL-2002 on admit one
      *> (pb7522-record-depending-varying-subscript).
      *>   cite.py: OK  §1985:III.2 p69
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522R8.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb7522-record-depending-85.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SQF RECORD IS VARYING IN SIZE FROM 1 TO 8
               DEPENDING ON LN (I).
       01  SQ-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  LN-TAB.
           05  LN PIC 9 OCCURS 3 TIMES.
       01  I  PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
