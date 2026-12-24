      *>--- conformance-case
      *> id: 2002-SR-14_8_10_2-3
      *> rules: [2002-SR-14.8.10.2-3]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.2 SR3: "Identifier-2 and identifier-3 shall be
      *> unsigned integer data items." The legal side: the line and the
      *> column of a DISPLAY are unsigned integer items. The statement
      *> is translated and not executed. The tests
      *> 2002-SR-14_8_10_2-3-2, 2002-SR-14_8_10_2-3-3 and
      *> 2002-SR-14_8_10_2-3-4 hold the refusals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSPAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LIN  PIC 99  VALUE 5.
       01 WS-COL  PIC 999 VALUE 10.
       01 WS-FLAG PIC X   VALUE "N".
       01 RESULT-GAP PIC X(60) VALUE ALL "*".
       SCREEN SECTION.
       01 SCR.
          05 VALUE "HI" LINE 1 COLUMN 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO WS-LIN
           IF WS-FLAG = "Y"
              DISPLAY SCR AT LINE NUMBER WS-LIN
                             COLUMN NUMBER WS-COL
           END-IF
           IF WS-LIN = 6
              DISPLAY RESULT-GAP
              DISPLAY "LINE OK"
           ELSE
              DISPLAY RESULT-GAP
              DISPLAY "LINE BAD"
           END-IF
           IF WS-COL = 10
              DISPLAY RESULT-GAP
              DISPLAY "COL OK"
           ELSE
              DISPLAY RESULT-GAP
              DISPLAY "COL BAD"
           END-IF
           STOP RUN.
