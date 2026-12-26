      *>--- conformance-case
      *> id: column_absolute_and_relative_without_alignment
      *> rules: [SR-13.18.14.3-9, 2014-SR-13.18.14.2-9,
      *>    2002-SR-13.16.14.2-9]
      *> accept: {from: 2002}
      *> output-file: {name: M109B05.TXT, expected:
      *>    column_absolute_and_relative_without_alignment.txt}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.3 SR9 (§2014:13.18.14.2 SR9,
      *> §2002:13.16.14.2 SR9): "If any of the operands is absolute
      *> and neither LEFT, CENTER, nor RIGHT is specified, LEFT is
      *> assumed." The operands are 5, which is absolute, and PLUS
      *> 2, which is relative. With LEFT the first AB is in the
      *> columns 5 and 6, and the second begins two columns after
      *> column 6, so it is in 8 and 9. Fails if the relative
      *> operand is refused as it is where LEFT is written, or if
      *> another alignment is assumed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109B05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "M109B05.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMNS ARE 5 PLUS 2 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE RPT
           DISPLAY "DONE"
           STOP RUN.
