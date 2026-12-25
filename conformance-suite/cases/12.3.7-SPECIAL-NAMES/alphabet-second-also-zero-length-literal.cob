      *>--- conformance-case
      *> id: alphabet-second-also-zero-length-literal
      *> rules: [SR-12.3.7.3-11, 2014-SR-12.3.6.2-11]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_special_names_literals
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR11, §2014:12.3.6.2 SR11: literal-1 to
      *> literal-6 and literal-9 "shall specify neither a
      *> symbolic-character figurative constant nor a zero-length
      *> literal."
      *> The first ALSO of the clause has a good literal and the second
      *> a zero-length one. Fails if only the literal after the first
      *> ALSO is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALSZLL2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET AZ IS "A" ALSO "B" ALSO "".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
