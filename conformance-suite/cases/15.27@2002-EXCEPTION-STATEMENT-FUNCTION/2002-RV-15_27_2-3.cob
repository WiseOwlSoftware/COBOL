      *>--- conformance-case
      *> id: 2002-RV-15_27_2-3
      *> rules: [2002-RV-15.27.2-3, 2014-RV-15.29.2-3,
      *>    2014-GR-14.6.12.1-p2, 2014-RV-15.29-p1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:15.27.2 RV3 (EXCEPTION-STATEMENT function). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: RV2: if the LOCATION option of the TURN
      *> directive was specified, the value is the name of the statement
      *> that raised the exception, uppercase, left-justified; what the
      *> text leaves to the implementor, which this test does not show:
      *> RV1: "If the LOCATION option ... is not specified and the
      *> implementor does not save the location information, the
      *> returned value is 31 spaces". Without WITH LOCATION, either the
      *> name or spaces is allowed; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON WITH LOCATION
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
