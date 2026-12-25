      *>--- conformance-case
      *> id: inspect-delimiter-and-converting-operands-control
      *> rules: [2002-SR-14.8.21.2-3, 2014-SR-14.9.21.2-3,
      *>    SR-14.9.22.3-3, 2002-SR-14.8.21.2-2, 2014-SR-14.9.21.2-2,
      *>    SR-14.9.22.3-2, 1985-SR-VI.6.18.3-2]
      *> accept: {from: 85}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> The control of
      *> inspect-numeric-literal-delimiter
      *> inspect-converting-to-binary-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSDEL-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "AB1A".
       01 N PIC 9 VALUE 0.
       01 E PIC 9(4) BINARY VALUE 7.
       01 Y PIC X(2) VALUE "YZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT X TALLYING N FOR CHARACTERS BEFORE INITIAL "1".
           IF N = 2 DISPLAY "TWO BEFORE" ELSE DISPLAY "WRONG".
           INSPECT X CONVERTING "AB" TO Y.
           DISPLAY X.
           STOP RUN.
