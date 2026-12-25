      *>--- conformance-case
      *> id: 2002-RV-15_24_2-1
      *> rules: [2002-RV-15.24.2-1, 2014-RV-15.26.2-1, 2014-RV-15.26-p1,
      *>    2014-FMT-15.26.1, 2002-RV-15.24-p1, 2002-FMT-15.24.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.24.2 RV1 (EXCEPTION-FILE-N function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXFN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION EXCEPTION-FILE-N = N"00"
               DISPLAY "ZEROS"
           ELSE
               DISPLAY "OTHER"
           END-IF
           STOP RUN.
