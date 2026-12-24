      *>--- conformance-case
      *> id: 2002-SR-13_16_33_2-12
      *> rules: [2002-SR-13.16.33.2-12]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.33.2 SR12: "Identifier-1 shall be described in the
      *> file, working-storage, local-storage, or linkage section as an
      *> elementary unsigned integer data item." The legal side: the
      *> line is an unsigned integer item. The tests
      *> 2002-SR-13_16_33_2-12-2, 2002-SR-13_16_33_2-12-3 and
      *> 2002-SR-13_16_33_2-12-4 hold the refusals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINETST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LIN PIC 99 VALUE 3.
       01 WS-ED PIC Z9.
       SCREEN SECTION.
       01 SCR1.
          05 FILLER LINE NUMBER IS WS-LIN
             COLUMN NUMBER IS 1 VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 2 TO WS-LIN
           MOVE WS-LIN TO WS-ED
           DISPLAY WS-ED
           DISPLAY "LINE CLAUSE OK"
           STOP RUN.
