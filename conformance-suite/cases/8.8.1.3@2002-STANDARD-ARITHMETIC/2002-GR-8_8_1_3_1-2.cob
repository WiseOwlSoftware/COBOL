      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_1-2
      *> rules: [2002-GR-8.8.1.3.1-2, 2014-GR-8.8.1.3.1-2,
      *>    2014-GR-8.8.1.3.1.1-p1, 2014-DOC-A.1-172,
      *>    2002-GR-8.8.1.3.1.1-p1]
      *> accept: [2002, 2014]
      *> requires: [A.4.12, arithmetic-standard-2002, A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.3.1 GR2 (Standard arithmetic). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 pilot by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIDIRNG.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T  PIC V9(27) VALUE .000000000000000000000000001.
       01 U  PIC 9(28)  VALUE 1000000000000000000000000000.
       01 R  PIC 9      VALUE 7.
       01 RE PIC 9.
       >>TURN EC-SIZE CHECKING ON
       01  RE-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SEC1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SEC1-P.
           DISPLAY "DECL=" FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
      *> 10**-999 is in range: back to 1
           COMPUTE R = ((((T ** 4) ** 4) ** 2) * (T ** 4)) * T
               * ((((U ** 4) ** 4) ** 2) * (U ** 4)) * U
           MOVE R TO RE
           MOVE RE TO RE-E
           DISPLAY "LOW-OK R=" RE-E
           MOVE 7 TO R
      *> 10**-1026 is below the range: underflow, not zero
           COMPUTE R = ((((T ** 4) ** 4) ** 2) * (T ** 4)) * T * T
               ON SIZE ERROR DISPLAY "LOW SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "LOW NO SIZE ERROR"
           END-COMPUTE
           MOVE R TO RE
           MOVE RE TO RE-E
           DISPLAY "LOW R=" RE-E
           COMPUTE R = ((((T ** 4) ** 4) ** 2) * (T ** 4)) * T * T
      *> 10**-1000 is the first power of ten below the range
           COMPUTE R = ((((T ** 4) ** 4) ** 2) * (T ** 4)) * T / 10
               ON SIZE ERROR
                   DISPLAY "LOW 1000 " FUNCTION EXCEPTION-STATUS
               NOT ON SIZE ERROR DISPLAY "LOW 1000 HELD"
           END-COMPUTE
      *> 10**999 is in range: back to 1
           MOVE 7 TO R
           COMPUTE R = ((((U ** 4) ** 4) ** 2) * (U ** 4)) * U
               * ((((T ** 4) ** 4) ** 2) * (T ** 4)) * T
           MOVE R TO RE
           MOVE RE TO RE-E
           DISPLAY "HIGH-OK R=" RE-E
           MOVE 7 TO R
      *> 9 * 10**999 is above 10**999 and still in range: back to 9
           COMPUTE R = ((((U ** 4) ** 4) ** 2) * (U ** 4)) * U * 9
               * ((((T ** 4) ** 4) ** 2) * (T ** 4)) * T
           MOVE R TO RE
           MOVE RE TO RE-E
           DISPLAY "HIGH 9 R=" RE-E
           MOVE 7 TO R
      *> 10**1000 exceeds 10**1000 - 10**968: overflow
           COMPUTE R = ((((U ** 4) ** 4) ** 2) * (U ** 4)) * U * 10
               ON SIZE ERROR DISPLAY "HIGH SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "HIGH NO SIZE ERROR"
           END-COMPUTE
           MOVE R TO RE
           MOVE RE TO RE-E
           DISPLAY "HIGH R=" RE-E
           COMPUTE R = ((((U ** 4) ** 4) ** 2) * (U ** 4)) * U * 10
      *> -(10**1000): the range is one of magnitudes
      *> (§2002:8.8.1.3.1.1), so this is an overflow too. A compiler
      *> that compares the signed value with the upper limit holds it
      *> and finds it only too large for R: EC-SIZE-TRUNCATION.
           COMPUTE R = ((((U ** 4) ** 4) ** 2) * (U ** 4)) * U * -10
               ON SIZE ERROR
                   DISPLAY "NEG SIZE ERROR " FUNCTION EXCEPTION-STATUS
               NOT ON SIZE ERROR DISPLAY "NEG NO SIZE ERROR"
           END-COMPUTE
           DISPLAY "END"
           STOP RUN.
