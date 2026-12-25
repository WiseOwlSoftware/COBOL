      *>--- conformance-case
      *> id: suite23_underflow_under_default_prohibited_is_fatal
      *> rules: [GR-14.7.5-4, GR-14.7.5-L3.5]
      *> accept: {from: 2023}
      *> requires: [A.3-9, A.3-17, A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2023:14.7.5 (without the SIZE ERROR phrase) 5): if the result
      *> is a nonzero value nearer to zero than permitted for the
      *> resultant "and the DEFAULT ROUNDED MODE IS PROHIBITED clause
      *> or the ROUNDED MODE IS PROHIBITED phrase is in effect, the
      *> EC-SIZE-TRUNCATION exception condition is set to exist; and
      *> processing proceeds as specified in 14.6.13.1.3, Fatal
      *> exception conditions. If a NOT SIZE ERROR phrase is specified,
      *> it is ignored." The clause gives the mode of a ROUNDED phrase
      *> without MODE. 0.5 is exact in F: it is stored. The exception
      *> procedure completes normally, so the run unit ends abnormally
      *> there. A compiler that looks for the word PROHIBITED in the
      *> statement alone stores zero and prints NOT SIZE ERROR.
      *> 0.5 - 0.5 is zero: "the nonzero result of an arithmetic
      *> statement" (4 of the list of cases) and "a nonzero value nearer
      *> to zero" (5) both leave it out, so ZERO STORED is displayed. A
      *> compiler that takes every stored zero for an underflow ends
      *> the run unit there.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23UDPR.
       OPTIONS.
           DEFAULT ROUNDED MODE IS PROHIBITED.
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
           COMPUTE F ROUNDED = 0.5
               NOT ON SIZE ERROR DISPLAY "STORED"
           END-COMPUTE
           COMPUTE F ROUNDED = 0.5 - 0.5
               NOT ON SIZE ERROR DISPLAY "ZERO STORED"
           END-COMPUTE
           COMPUTE F ROUNDED = 1.0E-60
               NOT ON SIZE ERROR DISPLAY "NOT SIZE ERROR"
           END-COMPUTE
           DISPLAY "AFTER THE COMPUTE"
           STOP RUN.
