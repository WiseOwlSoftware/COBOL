      *>--- conformance-case
      *> id: national-hexadecimal-literal-fixed-continuation-control
      *> rules: [SR-6.3.5-p5, 2014-SR-6.3.4-p6, 2002-SR-6.2.4-p6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> national-hexadecimal-literal-fixed-continuation: the literal
      *> is alphanumeric, X. The control marks the same fixed
      *> continuation indicator.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M12NXFK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X(80) VALUE X"414141414141414141414141414141414141414141
<<    -    "41414141".
       PROCEDURE DIVISION.
       MAIN-P.
           IF N = "AAAAAAAAAAAAAAAAAAAAAAAAA"
               DISPLAY "CONTINUED"
           END-IF
           STOP RUN.
