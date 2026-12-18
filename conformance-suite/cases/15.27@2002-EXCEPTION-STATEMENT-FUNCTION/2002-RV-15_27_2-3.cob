      *>--- conformance-case
      *> id: 2002-RV-15_27_2-3
      *> rules: [2002-RV-15.27.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.27.2 RV3 (EXCEPTION-STATEMENT function). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXSTMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 10.
       01 Z PIC 9(4) VALUE 0.
       01 R PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DIVIDE A BY Z GIVING R
               ON SIZE ERROR
                   IF FUNCTION EXCEPTION-STATEMENT = "DIVIDE"
                       DISPLAY "STMT DIVIDE"
                   ELSE
                       DISPLAY "STMT OTHER"
                   END-IF
           END-DIVIDE
           COMPUTE R = A / Z
               ON SIZE ERROR
                   IF FUNCTION EXCEPTION-STATEMENT = "COMPUTE"
                       DISPLAY "STMT COMPUTE"
                   ELSE
                       DISPLAY "STMT OTHER"
                   END-IF
           END-COMPUTE
           STOP RUN.
