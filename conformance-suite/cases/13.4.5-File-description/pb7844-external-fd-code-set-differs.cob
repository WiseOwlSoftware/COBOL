      *>--- conformance-case
      *> id: pb7844-external-fd-code-set-differs
      *> rules: [GR-13.4.5.4-2, 2014-GR-13.4.4.3-2, 2002-GR-13.3.4.3-2]
      *> requires: [A.3-27]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 13.4.5.4 GR2 (2014 13.4.4.3 GR2, 2002 13.3.4.3 GR2): "If the EXTERNAL clause is specified, all file
      *> description entries in the run unit that reference the same file connector as file-name shall obey the following
      *> rules:"
      *> "b) If any of the file description entries has a CODE-SET clause, all shall have a CODE-SET clause specifying the
      *> same character set."
      *> The first entry's alphabet is STANDARD-1 and the second's EBCDIC, two coded character sets.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7844I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-SET IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB7844.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           CODE-SET IS A-SET.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           CALL "PB7844J".
           STOP RUN.
       END PROGRAM PB7844I.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7844J.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-SET IS EBCDIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB7844.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           CODE-SET IS A-SET.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           GOBACK.
       END PROGRAM PB7844J.
