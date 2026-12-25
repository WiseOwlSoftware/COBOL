      *>--- conformance-case
      *> id: replace-produces-a-copy-statement-control
      *> rules: [2002-GR-7.1.3.3-9, 2014-GR-7.2.3.3-9, GR-7.2.4.4-9]
      *> accept: {from: 2002}
      *> files: [RPLPRD.cpy]
      *> source-format: fixed
      *>---
      *> The control of replace-produces-a-copy-statement: the word
      *> QQPLAY becomes DISPLAY, and the result is a DISPLAY statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLCPYC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
       MAIN-P.
<<     REPLACE LEADING ==QQ== BY ==DIS==. QQPLAY "RPLPRD".
           DISPLAY "END".
           STOP RUN.
