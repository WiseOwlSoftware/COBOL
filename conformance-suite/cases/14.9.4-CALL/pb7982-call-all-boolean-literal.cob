      *>--- conformance-case
      *> id: pb7982-call-all-boolean-literal
      *> rules: [SR-14.9.4.3-2, 2014-SR-14.9.4.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7982. ALL of a boolean literal is of class boolean,
      *> not "an alphanumeric or national literal" (§2023:14.9.4.3
      *> SR2), so it names no program. ALL "PB7982B" does
      *> (pb7982_call_cancel_figurative_program_name).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7982R.
       PROCEDURE DIVISION.
       MAIN.
           CALL ALL B"1".
           STOP RUN.
