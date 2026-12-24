      *>--- conformance-case
      *> id: pb4623_function_overflow_alone_and_beside_operator
      *> rules: [GR-14.7.5-5, GR-14.7.5-L3.3, GR-14.7.5-p2,
      *>     2002-GR-14.6.4-p2, 2014-RV-15.31.3-1, 2014-RV-15.32.3-1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40, 2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB4623 - a function's returned value that leaves the
      *> binary64 range is ONE condition whether it is the whole
      *> expression or an operand of an operator. FUNCTION EXP10 (400)
      *> is 1E400, farther from zero than the binary64 intermediate
      *> allows: 14.7.5 case 5 ("if native arithmetic is in effect and
      *> the implementor defines that the range of values allowed for
      *> the intermediate data item is to be checked", DOC-A.1-179: it
      *> is) and no-phrase rule 3 name EC-SIZE-OVERFLOW. FUNCTION EXP10
      *> (-400) is nonzero and nearer to zero than allowed: the same
      *> rules, EC-SIZE-UNDERFLOW. Alone (COMPUTE R = F) and beside an
      *> operator (COMPUTE R = 0 + F) must agree: R keeps its value and
      *> the USE declarative sees the same name both ways. The phrase
      *> changes nothing: function evaluation is item identification
      *> (14.6.4), and 14.7.5 p2 processes an EC-SIZE condition raised
      *> there "as defined for that exception condition and execution of
      *> the arithmetic statement ceases" (kb/Work PB8201).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4623FNOVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R   PIC S9(9) VALUE 7.
       01  R-E PIC +999999999.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SZ-P.
           DISPLAY "  DECLARATIVE " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "ALONE OVF"
           COMPUTE R = FUNCTION EXP10 (400)
               ON SIZE ERROR DISPLAY "  SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "  NOT ON SIZE ERROR"
           END-COMPUTE
           MOVE R TO R-E
           DISPLAY "R=" R-E
           DISPLAY "BESIDE OVF"
           COMPUTE R = 0 + FUNCTION EXP10 (400)
               ON SIZE ERROR DISPLAY "  SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "  NOT ON SIZE ERROR"
           END-COMPUTE
           MOVE R TO R-E
           DISPLAY "R=" R-E
           DISPLAY "ALONE UNF"
           COMPUTE R = FUNCTION EXP10 (-400)
               ON SIZE ERROR DISPLAY "  SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "  NOT ON SIZE ERROR"
           END-COMPUTE
           MOVE R TO R-E
           DISPLAY "R=" R-E
           DISPLAY "BESIDE UNF"
           COMPUTE R = 0 + FUNCTION EXP10 (-400)
               ON SIZE ERROR DISPLAY "  SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "  NOT ON SIZE ERROR"
           END-COMPUTE
           MOVE R TO R-E
           DISPLAY "R=" R-E
           DISPLAY "NO PHRASE ALONE"
           COMPUTE R = FUNCTION EXP10 (400)
           MOVE R TO R-E
           DISPLAY "R=" R-E
           DISPLAY "NO PHRASE BESIDE"
           COMPUTE R = 0 + FUNCTION EXP10 (400)
           MOVE R TO R-E
           DISPLAY "R=" R-E
           STOP RUN.
