      *>--- conformance-case
      *> id: 2002-FMT-15_53_1
      *> rules: [2002-FMT-15.53.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.53.1: the function with argument-1 alone, and with
      *> argument-1 and argument-2. Which national characters it
      *> returns is the implementor's (§2002:15.53.3 RV1), so the
      *> program looks at the length of each result only.
      *> A compiler that refuses one of the two forms does not compile
      *> the program. One that returns no character displays EMPTY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATOF.
       PROCEDURE DIVISION.
           IF FUNCTION LENGTH (FUNCTION NATIONAL-OF ("ABC")) > 0
              DISPLAY "FORM 1 OK"
           ELSE
              DISPLAY "FORM 1 EMPTY"
           END-IF
           IF FUNCTION LENGTH (FUNCTION NATIONAL-OF ("ABC" N"?"))
              > 0
              DISPLAY "FORM 2 OK"
           ELSE
              DISPLAY "FORM 2 EMPTY"
           END-IF
           STOP RUN.
