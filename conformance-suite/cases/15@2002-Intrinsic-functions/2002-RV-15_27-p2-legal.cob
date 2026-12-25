      *>--- conformance-case
      *> id: 2002-RV-15_27-p2-legal
      *> rules: [2002-RV-15.28-p2, 2014-RV-15.30-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Type alphanumeric of EXCEPTION-STATUS (§2002:15.28 p2): it is
      *> a sending operand of MOVE and of STRING beside alphanumeric
      *> operands, and equals SPACES when no exception was raised. Of
      *> type national it cannot stand beside them in the STRING.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T27.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
           MOVE FUNCTION EXCEPTION-STATUS TO W
           DISPLAY "[" W "]"
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "ALNUM SPACES"
           ELSE
               DISPLAY "NOT SPACES"
           END-IF
           STRING "X" DELIMITED BY SIZE
                  FUNCTION EXCEPTION-STATUS DELIMITED BY SPACE
                  "Y" DELIMITED BY SIZE
                  INTO W
           END-STRING
           DISPLAY "[" W "]"
           STOP RUN.
