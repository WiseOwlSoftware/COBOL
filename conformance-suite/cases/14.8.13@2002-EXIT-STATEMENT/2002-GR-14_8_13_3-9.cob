      *>--- conformance-case
      *> id: 2002-GR-14_8_13_3-9
      *> rules: [2002-GR-14.8.13.3-9, 2014-GR-14.9.13.3-9,
      *>    GR-14.9.14.4-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.13.3 GR9: control passes behind the END-PERFORM
      *> "that matches the most closely preceding, and as yet
      *> unterminated, inline PERFORM statement". In the first loop the
      *> EXIT PERFORM leaves the inner PERFORM alone. In the second loop
      *> the inner PERFORM is terminated when EXIT PERFORM is executed,
      *> with I = 2, so the outer one is left: one line, for I = 1. A
      *> compiler that still takes the inner one shows more lines, or
      *> does not end.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 0.
       01 J PIC 9 VALUE 0.
       01 CNT PIC 99 VALUE 0.
       01  I-E PIC X.
       01  J-E PIC X.
       01  CNT-E PIC Z9.
       PROCEDURE DIVISION.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > 5
                   IF J = 3
                       EXIT PERFORM
                   END-IF
                   ADD 1 TO CNT
               END-PERFORM
               MOVE I TO I-E
               MOVE J TO J-E
               DISPLAY "I=" I-E " J=" J-E
           END-PERFORM
           MOVE CNT TO CNT-E
           DISPLAY "CNT=" CNT-E
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               PERFORM 2 TIMES
                   CONTINUE
               END-PERFORM
               IF I = 2
                   EXIT PERFORM
               END-IF
               MOVE I TO I-E
               DISPLAY "AFTER THE INNER ONE " I-E
           END-PERFORM
           STOP RUN.
