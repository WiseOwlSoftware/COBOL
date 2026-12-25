      *>--- conformance-case
      *> id: suite23_push_and_pop_of_flags_leap_second_and_words
      *> rules: [SR-7.3.20.3-1, SR-7.3.22.3-1, SR-7.3.20.3-2,
      *>    SR-7.3.22.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.22.3 SR1: "Directive-name shall be the name of a
      *> compiler directive other than an EVALUATE, IF, PAGE, POP, or
      *> PUSH directive." §2023:7.3.20.3 SR1 says the same of POP.
      *> LEAP-SECOND may not stand in a compilation unit
      *> (§2023:7.3.17.3 SR1), and COBOL-WORDS stands only before the
      *> first IDENTIFICATION DIVISION (§2023:7.3.10.3 SR1), so their
      *> PUSH and POP precede the program; FLAG-02 and FLAG-14 stand
      *> between statements (§2023:7.3.14.3 SR1, §2023:7.3.15.3 SR1).
      *> Fails if the list of accepted directive-names lacks one of
      *> the five.
       >>PUSH LEAP-SECOND
       >>POP LEAP-SECOND
       >>PUSH COBOL-WORDS
       >>POP COBOL-WORDS
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23PPF.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "A"
       >>PUSH FLAG-02
       >>POP FLAG-02
           DISPLAY "B"
       >>PUSH FLAG-14
       >>POP FLAG-14
           DISPLAY "C"
       >>PUSH REF-MOD-ZERO-LENGTH
       >>POP REF-MOD-ZERO-LENGTH
           DISPLAY "D"
           STOP RUN.
