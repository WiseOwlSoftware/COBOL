      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_6-p1-2
      *> rules: [2002-GR-8.3.1.1.6-p1, 2014-GR-8.3.1.1.6-p1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.6 p1 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> An exception-name in a >>TURN directive and a USE AFTER
      *> EXCEPTION CONDITION identifies an exception condition of the
      *> 14.5.12.1 list: EC-SIZE-ZERO-DIVIDE, checked ON, exists after a
      *> divide by zero and the declarative runs for it.
       >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 10.
       01 B PIC 9(3) VALUE 0.
       01 C PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ZD SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
       ZD-1.
           IF FUNCTION EXCEPTION-STATUS (1:20) = "EC-SIZE-ZERO-DIVIDE "
               DISPLAY "ZD DECLARATIVE"
           ELSE
               DISPLAY "OTHER " FUNCTION EXCEPTION-STATUS
           END-IF
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           DIVIDE A BY B GIVING C
           DISPLAY "C=" C
           STOP RUN.
