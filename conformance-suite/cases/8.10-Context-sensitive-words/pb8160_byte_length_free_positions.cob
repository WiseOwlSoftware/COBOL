      *>--- conformance-case
      *> id: pb8160_byte_length_free_positions
      *> rules: [SR-8.10-T1.16, 2002-SR-8.10-T1.8, 2014-SR-8.10-T1.10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8160 - the control: BYTE-LENGTH OF W-X is the
      *> keyword (3 bytes), and in the second place of an expression,
      *> inside parentheses and in a VALUE clause, where no format
      *> prints it, the word is the constant 4.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8160E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BYTE-LENGTH CONSTANT AS 4.
       01  W-X PIC X(3).
       01  C-1 CONSTANT AS BYTE-LENGTH OF W-X.
       01  C-2 CONSTANT AS 1 + BYTE-LENGTH.
       01  C-3 CONSTANT AS (BYTE-LENGTH) + 2.
       01  N-1 PIC 9 VALUE C-1.
       01  N-2 PIC 9 VALUE C-2.
       01  N-3 PIC 9 VALUE C-3.
       01  N-4 PIC 9 VALUE BYTE-LENGTH.
       01  E-1 PIC 9/.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N-1 TO E-1
           DISPLAY E-1
           MOVE N-2 TO E-1
           DISPLAY E-1
           MOVE N-3 TO E-1
           DISPLAY E-1
           MOVE N-4 TO E-1
           DISPLAY E-1
           STOP RUN.
