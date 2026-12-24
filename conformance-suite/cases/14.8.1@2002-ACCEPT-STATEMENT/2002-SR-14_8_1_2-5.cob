      *>--- conformance-case
      *> id: 2002-SR-14_8_1_2-5
      *> rules: [2002-SR-14.8.1.2-5]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:14.8.1.2 SR5: "Identifier-3 and identifier-4 shall be
      *> unsigned integer data items." The legal side: the line and the
      *> column of an ACCEPT are unsigned integer items. The statement
      *> is translated and not executed. The tests
      *> 2002-SR-14_8_1_2-5-2, 2002-SR-14_8_1_2-5-3 and
      *> 2002-SR-14_8_1_2-5-4 hold the refusals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LIN   PIC 9(2) VALUE 5.
       01 WS-COL   PIC 9(2) VALUE 10.
       01 WS-SUM   PIC 9(3) VALUE 0.
       01 WS-FLD   PIC X(5) VALUE "HELLO".
       01 WS-FLAG  PIC X VALUE "N".
       01 RESULT-GAP PIC X(60) VALUE ALL "*".
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(5) USING WS-FLD.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
              ACCEPT SCR AT LINE WS-LIN COLUMN WS-COL
           END-IF
           ADD WS-LIN WS-COL GIVING WS-SUM
           IF WS-SUM = 15
              DISPLAY RESULT-GAP
              DISPLAY "SUM OK"
           ELSE
              DISPLAY RESULT-GAP
              DISPLAY "SUM BAD"
           END-IF
           DISPLAY RESULT-GAP
           DISPLAY WS-FLD
           STOP RUN.
