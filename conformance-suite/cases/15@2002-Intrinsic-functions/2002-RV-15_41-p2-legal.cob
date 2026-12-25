      *>--- conformance-case
      *> id: 2002-RV-15_41-p2-legal
      *> rules: [2002-RV-15.16-p1, 2002-RV-15.16-p2, 2014-RV-15.18-p1,
      *>    2014-RV-15.18-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> CURRENT-DATE returns a 21-character alphanumeric value
      *> (§2002:15.16 p1 and p2): moved to 30 positions it is padded
      *> with spaces from position 22, and it stands in a STRING beside
      *> alphanumeric literals. Of another length the first or third
      *> line differs; of type national it cannot stand in the STRING.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ANFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-BUF   PIC X(30) VALUE ALL "*".
       01 WS-LEN   PIC 99.
       01 WS-PART  PIC X(25).
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION CURRENT-DATE TO WS-BUF
           IF WS-BUF (22:9) = SPACES
               DISPLAY "PADDED WITH SPACES"
           ELSE
               DISPLAY "NOT PADDED"
           END-IF
           IF WS-BUF (1:8) IS NUMERIC
               DISPLAY "DATE DIGITS OK"
           ELSE
               DISPLAY "DATE DIGITS BAD"
           END-IF
           COMPUTE WS-LEN =
               FUNCTION LENGTH (FUNCTION CURRENT-DATE)
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY "LENGTH " WS-LEN-E
           MOVE SPACES TO WS-PART
           STRING "X" DELIMITED BY SIZE
                  FUNCTION CURRENT-DATE (1:4) DELIMITED BY SIZE
                  "Y" DELIMITED BY SIZE
                  INTO WS-PART
           END-STRING
           IF WS-PART (1:1) = "X" AND WS-PART (6:1) = "Y"
              AND WS-PART (7:19) = SPACES
               DISPLAY "STRING OK"
           ELSE
               DISPLAY "STRING BAD"
           END-IF
           STOP RUN.
