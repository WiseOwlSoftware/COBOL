      *>--- conformance-case
      *> id: pb7844-external-fd-linage-differs
      *> rules: [GR-13.4.5.4-2, 2014-GR-13.4.4.3-2, 2002-GR-13.3.4.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 13.4.5.4 GR2 (2014 13.4.4.3 GR2, 2002 13.3.4.3 GR2): "If the EXTERNAL clause is specified, all file
      *> description entries in the run unit that reference the same file connector as file-name shall obey the following
      *> rules:"
      *> "c) If any of the file description entries has a LINAGE clause, all shall have a LINAGE clause specifying 1. the same
      *> corresponding values for any literals specified 2. the same corresponding external data items."
      *> The two entries write LINAGE IS 20 LINES and LINAGE IS 30 LINES.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7844G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB7844.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           LINAGE IS 20 LINES.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           CALL "PB7844H".
           STOP RUN.
       END PROGRAM PB7844G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7844H.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB7844.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           LINAGE IS 30 LINES.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           GOBACK.
       END PROGRAM PB7844H.
