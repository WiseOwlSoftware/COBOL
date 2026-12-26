      *>--- conformance-case
      *> id: format_of_a_boolean_literal
      *> rules: [2002-GR-13.16.22.3-2, 2014-GR-13.18.24.3-2,
      *>    GR-13.18.24.4-2, GR-14.9.51.4-8]
      *> accept: {from: 2002}
      *> requires: [A.4.8, A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.22.3 GR2c: F has no record description entry,
      *> so a boolean literal of 4 positions in the FROM phrase is
      *> described by "01 PIC 1(n)" with n 4, and the INTO operand
      *> describes it for a READ, with the same picture and usage:
      *> the value comes back (GR11). An identifier, an
      *> alphanumeric and a national literal are in
      *> format_record_less_operand_entry_2002.
      *> A REWRITE and a numeric literal cannot be reached: a file
      *> with a FORMAT clause is not opened I-O (§2002:14.8.26.2
      *> SR7), so there is no REWRITE, and the literal of a WRITE
      *> FILE is alphanumeric, boolean or national (§2002:14.8.47.2
      *> SR7), so none is numeric.
      *> Fails if the literal is given a description whose value is
      *> not the four positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTLIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "FMTLIT.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
           FORMAT CHARACTER DATA.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  I-B PIC 1(4).
       01  I-X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           WRITE FILE F FROM B"1010"
           DISPLAY "WRITE " FS
           CLOSE F
           OPEN INPUT F
           READ F INTO I-B
           MOVE I-B TO I-X
           DISPLAY "READ " FS " " I-X
           CLOSE F
           STOP RUN.
