      *>--- conformance-case
      *> id: pb7844-external-fd-record-clauses-differ
      *> rules: [GR-13.4.5.4-2, 2014-GR-13.4.4.3-2, 2002-GR-13.3.4.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 13.4.5.4 GR2 (2014 13.4.4.3 GR2, 2002 13.3.4.3 GR2): "If the EXTERNAL clause is specified, all file
      *> description entries in the run unit that reference the same file connector as file-name shall obey the following
      *> rules:"
      *> "d) All file description entries shall have the same smallest and largest record size."
      *> The one record is described alike and the RECORD clauses state 1 to 100 bytes and 1 to 50.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7844C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB7844.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           CALL "PB7844D".
           STOP RUN.
       END PROGRAM PB7844C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7844D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB7844.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           RECORD IS VARYING IN SIZE FROM 1 TO 50 CHARACTERS.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           GOBACK.
       END PROGRAM PB7844D.
