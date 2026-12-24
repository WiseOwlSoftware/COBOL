      *>--- conformance-case
      *> id: pb7844_external_fd_entries_agree
      *> rules: [GR-13.4.5.4-2, 2014-GR-13.4.4.3-2, 2002-GR-13.3.4.3-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 13.4.5.4 GR2 (2014 13.4.4.3 GR2, 2002 13.3.4.3 GR2): "If the EXTERNAL clause is specified, all file
      *> description entries in the run unit that reference the same file connector as file-name shall obey the following
      *> rules:"
      *> The control: the two entries write the same BLOCK CONTAINS and LINAGE clauses and state the same smallest and largest
      *> record size, 1 and 100 bytes, and describe different records of the file, so the program is legal; the second
      *> program's record is the first one's area.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7844K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB7844.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           BLOCK CONTAINS 1 TO 5 RECORDS
           RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
           LINAGE IS 20 LINES.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT XF.
           MOVE "AAAAAAAAAA" TO R1.
           CALL "PB7844L".
           DISPLAY R1.
           CLOSE XF.
           STOP RUN.
       END PROGRAM PB7844K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7844L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB7844.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           BLOCK CONTAINS 1 TO 5 RECORDS
           RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
           LINAGE IS 20 LINES.
       01  R2 PIC X(100).
       PROCEDURE DIVISION.
       P1.
           DISPLAY R2 (1:10).
           MOVE "BBBBB" TO R2 (1:5).
           GOBACK.
       END PROGRAM PB7844L.
