      *>--- conformance-case
      *> id: suite23-pop-flag-14-inside-a-statement
      *> rules: [SR-7.3.20.3-2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_push_and_pop_of_further_directives
      *> source-format: fixed
      *>---
      *> §2023:7.3.20.3 SR2: "If directive-name is specified, the POP
      *> directive shall not be specified where directive-name must not
      *> be specified." FLAG-14 may stand "only between statements in
      *> the procedure division" (§2023:7.3.15.3 SR1), and the marked
      *> line stands inside a DISPLAY statement.
      *> Fails if the marked line is accepted in silence.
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
<<     >>POP FLAG-14
               "D"
           DISPLAY "E"
           STOP RUN.
