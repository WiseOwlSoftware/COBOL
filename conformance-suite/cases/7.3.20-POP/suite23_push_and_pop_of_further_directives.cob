      *>--- conformance-case
      *> id: suite23_push_and_pop_of_further_directives
      *> rules: [SR-7.3.20.3-1, SR-7.3.22.3-1, SR-7.3.20.3-2,
      *>    SR-7.3.22.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.20.3 SR1 and §2023:7.3.22.3 SR1: directive-name is
      *> "the name of a compiler directive" other than EVALUATE, IF,
      *> PAGE, POP and PUSH. COBOL-WORDS and LEAP-SECOND are named
      *> where they may be specified, before the first IDENTIFICATION
      *> DIVISION, the others between statements (SR2 of both).
      *> The control of suite23-pop-flag-14-inside-a-statement. Fails
      *> if one of the seven names is refused.
       >>PUSH COBOL-WORDS
       >>POP COBOL-WORDS
       >>PUSH LEAP-SECOND
       >>POP LEAP-SECOND
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23PPF.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "A"
       >>PUSH FLAG-02
       >>POP FLAG-02
       >>PUSH REF-MOD-ZERO-LENGTH
       >>POP REF-MOD-ZERO-LENGTH
       >>PUSH CALL-CONVENTION
       >>POP CALL-CONVENTION
       >>PUSH DISPLAY
       >>POP DISPLAY
           DISPLAY "B"
       >>PUSH FLAG-14
           DISPLAY "C"
               "D"
       >>POP FLAG-14
           DISPLAY "E"
           STOP RUN.
