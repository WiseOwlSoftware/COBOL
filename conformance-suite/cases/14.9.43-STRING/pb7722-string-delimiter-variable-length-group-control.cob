      *>--- conformance-case
      *> id: pb7722-string-delimiter-variable-length-group-control
      *> rules: [SR-14.9.43.3-11, SR-8.5.1.12.1-p2,
      *>    2014-SR-14.9.39.2-11]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of pb7722-string-delimiter-variable-length-group: no
      *> operand is a variable-length group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7722SB.
      *> 14.9.43.3 SR11 (2014 14.9.39.2 SR11): "Identifier-1, identifier-2, or identifier-3
      *> shall not specify a variable-length group."  V2 holds a dynamic-length elementary
      *> item, so it is one (8.5.1.12).  Here it is identifier-2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V2.
          05 VB PIC X(2) VALUE "ab".
          05 VD PIC X VALUE "q".
       01 X PIC X(6) VALUE "xab,cd".
       01 Y PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           STRING X DELIMITED BY V2 INTO Y.
           DISPLAY "DONE".
           STOP RUN.
