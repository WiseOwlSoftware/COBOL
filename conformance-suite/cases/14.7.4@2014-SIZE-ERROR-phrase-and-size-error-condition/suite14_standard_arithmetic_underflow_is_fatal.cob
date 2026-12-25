      *>--- conformance-case
      *> id: suite14_standard_arithmetic_underflow_is_fatal
      *> rules: [2014-GR-14.7.4-L3.6]
      *> accept: [2014]
      *> requires: [A.3-3, A.3-17, A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2014:14.7.4 (without the SIZE ERROR phrase) 6): with
      *> standard-decimal arithmetic and a result "nearer to zero than
      *> permitted for the associated resultant data item, the
      *> EC-SIZE-TRUNCATION exception condition is set to exist; and
      *> processing proceeds as specified in 14.6.12.1.2, Fatal
      *> exception conditions. If a NOT SIZE ERROR phrase is specified,
      *> it is ignored". The exception procedure completes normally, so
      *> the run unit ends abnormally there. A compiler that takes the
      *> phrase, or goes on after the procedure, prints another line.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14SAUN.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-BINARY-32.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       D-1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           COMPUTE F = 1.0E-5
               NOT ON SIZE ERROR DISPLAY "STORED"
           END-COMPUTE
           COMPUTE F = 1.0E-60
               NOT ON SIZE ERROR DISPLAY "NOT SIZE ERROR"
           END-COMPUTE
           DISPLAY "AFTER THE COMPUTE"
           STOP RUN.
