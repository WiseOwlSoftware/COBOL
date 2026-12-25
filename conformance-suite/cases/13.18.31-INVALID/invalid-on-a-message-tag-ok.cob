      *>--- conformance-case
      *> id: invalid-on-a-message-tag-ok
      *> rules: [SR-13.18.31.3-1]
      *> accept: {from: 2023}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of invalid-on-a-message-tag:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVMTAG-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Z PIC X VALUE "N".
       01  X PIC X INVALID WHEN Z = "Q".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
