      *>--- conformance-case
      *> id: 1985-GR-XII_3_4-5
      *> rules: [1985-GR-XII.3.4-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], why: "the text of the REPLACE
      *>    statement and the text it replaces decide it"}
      *> control: 1985-GR-XII_3_4-5-control
      *>---
      *> §1985:XII.3.4 GR5: "The text produced as a result of the
      *> processing of a REPLACE statement must contain neither a COPY
      *> statement nor a REPLACE statement."
      *> The replacement of XREP turns the marked line into a REPLACE
      *> statement; in the control it turns it into a DISPLAY statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPL85.
       PROCEDURE DIVISION.
           REPLACE ==XREP== BY ==REPLACE==.
       MAIN-PARA.
           DISPLAY "START".
<<         XREP ==A== BY ==B==.
           DISPLAY "OK".
           STOP RUN.
