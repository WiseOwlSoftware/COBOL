      *>--- conformance-case
      *> id: suite23-turn-directive-word-for-a-file-name
      *> rules: [SR-7.3.25.3-1, 2014-SR-7.3.20.2-1, 2002-SR-7.2.19.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: turn_directives_well_formed
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.25.3 SR1 (§2014:7.3.20.2 SR1, §2002:7.2.19.2 SR1):
      *> "Any user-defined word that duplicates a
      *> compiler-directive word is interpreted as a compiler-directive
      *> word rather than as file-name-1." LISTING is one, so the
      *> directive has a word its general format has not.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNOK.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>TURN EC-I-O LISTING CHECKING ON
       >>TURN EC-ALL CHECKING OFF
           DISPLAY "DONE"
           STOP RUN.
