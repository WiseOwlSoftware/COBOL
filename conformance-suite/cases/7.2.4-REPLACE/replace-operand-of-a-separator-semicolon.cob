      *>--- conformance-case
      *> id: replace-operand-of-a-separator-semicolon
      *> rules: [SR-7.2.4.3-3, 2014-SR-7.2.3.2-3, 2002-SR-7.1.3.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: replace_after_a_space_without_a_directive
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.3 SR3 (§2014:7.2.3.2, §2002:7.1.3.2):
      *> "Pseudo-text-1 shall contain one or more text-words, at least
      *> one of which shall be neither a separator comma nor a separator
      *> semicolon." The one on the marked line holds a separator
      *> semicolon, a semicolon with its space (§2023:8.3.5), and
      *> nothing else.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPSEMI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       01 BBB PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
           DISPLAY AAA.
           CONTINUE.
<<     REPLACE ==; == BY ==BBB==.
           DISPLAY BBB.
           STOP RUN.
