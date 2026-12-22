      *>--- conformance-case
      *> id: pb7844-external-fd-record-sizes-differ
      *> rules: [GR-13.4.5.4-2, 2014-GR-13.4.4.3-2, 2002-GR-13.3.4.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 13.4.5.4 GR2 (2014 13.4.4.3 GR2, 2002 13.3.4.3 GR2): "If the EXTERNAL clause is specified, all file
      *> description entries in the run unit that reference the same file connector as file-name shall obey the following
      *> rules:"
      *> "d) All file description entries shall have the same smallest and largest record size."
      *> With no RECORD clause the sizes are those of the record description entries (13.18.43.4 GR5): 10 bytes and 100. The
      *> records have different names, so no record has two descriptions. WiseOwl refuses the second entry, COBOL6847.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7844A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB7844.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           CALL "PB7844B".
           STOP RUN.
       END PROGRAM PB7844A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7844B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB7844.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  R2 PIC X(100).
       PROCEDURE DIVISION.
       P1.
           GOBACK.
       END PROGRAM PB7844B.
