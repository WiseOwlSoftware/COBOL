      *>--- conformance-case
      *> id: picture-constant-integer-passes-50-characters
      *> rules: [2002-SR-13.16.38.2-7, 2002-SR-13.16.38.2-4]
      *> flag: {kind: syntax, at: [2002]}
      *> control: picture-constant-integer-passes-50-characters-ok
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.2 SR7: "The integer may be specified by a
      *> constant-name, in which case the length of the integer, not
      *> the length of the constant-name, is counted toward the
      *> maximum number of characters in character-string-1." SR4:
      *> that maximum "is 50".
      *> N is 333: X(333) has 6 characters, with 45 more X the string
      *> has 51. Counted with the name it has 49, and with nothing for
      *> the integer 48: a compiler that counts so accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICC51.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N CONSTANT AS 333.
<<     01  A PIC X(N)XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       01  LEN-A PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LENGTH (A) TO LEN-A
           DISPLAY LEN-A
           STOP RUN.
