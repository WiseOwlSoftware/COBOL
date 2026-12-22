      *>--- conformance-case
      *> id: pb7844-external-fd-block-contains-absent
      *> rules: [GR-13.4.5.4-2, 2014-GR-13.4.4.3-2, 2002-GR-13.3.4.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 13.4.5.4 GR2 (2014 13.4.4.3 GR2, 2002 13.3.4.3 GR2): "If the EXTERNAL clause is specified, all file
      *> description entries in the run unit that reference the same file connector as file-name shall obey the following
      *> rules:"
      *> "a) If any of the file description entries has a BLOCK CONTAINS clause, all shall have a BLOCK CONTAINS clause
      *> specifying the same minimum and maximum size of the physical record."
      *> The first entry writes none and the second writes BLOCK CONTAINS 10 RECORDS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7844E.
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
           CALL "PB7844F".
           STOP RUN.
       END PROGRAM PB7844E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7844F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB7844.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           BLOCK CONTAINS 10 RECORDS.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           GOBACK.
       END PROGRAM PB7844F.
