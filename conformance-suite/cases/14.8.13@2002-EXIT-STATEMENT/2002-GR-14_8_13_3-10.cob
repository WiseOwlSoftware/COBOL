      *>--- conformance-case
      *> id: 2002-GR-14_8_13_3-10
      *> rules: [2002-GR-14.8.13.3-10, 2014-GR-14.9.13.3-10,
      *>    GR-14.9.14.4-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.13.3 GR10: control passes before the END-PERFORM
      *> "that matches the most closely preceding, and as yet
      *> unterminated, inline PERFORM statement". In the last loop the
      *> inner PERFORM is terminated when EXIT PERFORM CYCLE is executed,
      *> with WS-I = 2, so the outer one goes on with 3: the lines for 1
      *> and 3. A compiler that takes the terminated one shows a line
      *> for 2 also.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CYCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-I     PIC 9(2) VALUE 0.
       01 WS-SUM   PIC 9(4) VALUE 0.
       01 WS-J     PIC 9(2) VALUE 0.
       01 WS-K     PIC 9(2) VALUE 0.
       01 WS-CNT   PIC 9(4) VALUE 0.
       01 WS-OCNT  PIC 9(4) VALUE 0.
       01  WS-SUM-E PIC ZZZ9.
       01  WS-I-E PIC Z9.
       01  WS-CNT-E PIC ZZZ9.
       01  WS-OCNT-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 5
               IF WS-I = 3
                   EXIT PERFORM CYCLE
               END-IF
               ADD WS-I TO WS-SUM
           END-PERFORM
           MOVE WS-SUM TO WS-SUM-E
           DISPLAY WS-SUM-E
           MOVE WS-I TO WS-I-E
           DISPLAY WS-I-E
           PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > 2
               PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 3
                   IF WS-K = 2
                       EXIT PERFORM CYCLE
                   END-IF
                   ADD 1 TO WS-CNT
               END-PERFORM
               ADD 1 TO WS-OCNT
           END-PERFORM
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY WS-CNT-E
           MOVE WS-OCNT TO WS-OCNT-E
           DISPLAY WS-OCNT-E
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
               PERFORM 2 TIMES
                   CONTINUE
               END-PERFORM
               IF WS-I = 2
                   EXIT PERFORM CYCLE
               END-IF
               MOVE WS-I TO WS-I-E
               DISPLAY "AFTER THE INNER ONE " WS-I-E
           END-PERFORM
           STOP RUN.
