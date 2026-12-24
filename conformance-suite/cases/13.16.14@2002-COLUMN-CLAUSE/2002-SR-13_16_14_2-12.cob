      *>--- conformance-case
      *> id: 2002-SR-13_16_14_2-12
      *> rules: [2002-SR-13.16.14.2-12]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.14.2 SR12: "Identifier-1 shall be described in the
      *> file, working-storage, local-storage, or linkage section as an
      *> elementary unsigned integer data item." The legal side: an
      *> unsigned integer item gives a column and an increment. The
      *> tests 2002-SR-13_16_14_2-12-2, 2002-SR-13_16_14_2-12-3 and
      *> 2002-SR-13_16_14_2-12-4 hold the refusals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-COL PIC 99 VALUE 7.
       SCREEN SECTION.
       01  SCR.
           05 LINE 1 COLUMN WS-COL VALUE "ABC".
           05 COLUMN PLUS WS-COL VALUE "DEF".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COLUMN IDENTIFIER ACCEPTED"
           STOP RUN.
