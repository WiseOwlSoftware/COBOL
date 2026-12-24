      *>--- conformance-case
      *> id: 2002-SR-13_16_23_2-1
      *> rules: [2002-SR-13.16.23.2-1]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.23.2 SR1: "Identifier-1 shall be defined in the
      *> file, working-storage, local-storage, or linkage section." The
      *> legal side: the item of the FROM clause is in the
      *> working-storage section. The test 2002-SR-13_16_23_2-1-2 holds
      *> the refusal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FROMTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(5) VALUE "HELLO".
       SCREEN SECTION.
       01  SCR.
           05 LINE 1 COLUMN 1 PIC X(5) FROM WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-NAME
           DISPLAY "DONE"
           STOP RUN.
