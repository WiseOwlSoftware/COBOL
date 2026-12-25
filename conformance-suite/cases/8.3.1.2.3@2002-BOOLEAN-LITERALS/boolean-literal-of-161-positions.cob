      *>--- conformance-case
      *> id: boolean-literal-of-161-positions
      *> rules: [2002-SR-8.3.1.2.3.2-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: boolean-literal-of-161-positions-control
      *>---
      *> §2002:8.3.1.2.3.2 SR1: the length of a boolean literal "shall
      *> be greater than zero and less than or equal to 160 boolean
      *> character positions". The one that begins on the marked line
      *> has 161.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOL161.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 1(161).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE B"111111111111111111111111111111111111111111111"-
               "111111111111111111111111111111111111111111111"-
               "111111111111111111111111111111111111111111111"-
               "11111111111111111111111111"
               TO W.
           DISPLAY "OK".
           STOP RUN.
