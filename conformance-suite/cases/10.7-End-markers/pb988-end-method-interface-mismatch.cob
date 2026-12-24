      *>--- conformance-case
      *> id: pb988-end-method-interface-mismatch
      *> rules: [SR-10.7.3-5, 2014-SR-10.7.2-5, 2002-SR-10.6.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb988-end-method-interface-mismatch-control
      *> source-format: fixed
      *>---
      *> kb/Work PB988 - ISO/IEC 1989:2023 section 10.7.3 SR5:
      *>   "Method-name-1 shall be identical to the method-name
      *>   declared in the corresponding METHOD-ID paragraph."
      *>   cite.py: OK  10.7.3 5)
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB988I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
<<     END METHOD PONG.
       END INTERFACE PB988I.
