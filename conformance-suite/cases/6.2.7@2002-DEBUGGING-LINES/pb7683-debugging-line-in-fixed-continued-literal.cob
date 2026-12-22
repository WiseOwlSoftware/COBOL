      *>--- conformance-case
      *> id: pb7683-debugging-line-in-fixed-continued-literal
      *> rules: [2002-GR-6.2.7-p3, 2002-SR-6.2.4-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7683 - the fixed form of the same rule, without WITH
      *> DEBUGGING MODE. §2002:6.2.4 SR1 continues the literal when "the
      *> next line that is not a comment line or a blank line contains a
      *> fixed continuation indicator"; the next such line is the
      *> debugging line (§2002:6.2.7 p3, §2002:6.4 p1), whose indicator
      *> area holds D. Legal at COBOL-85, which has no logical
      *> conversion: pb1914_debugging_line_between_literal_parts.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7683D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(80).
       PROCEDURE DIVISION.
           MOVE "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      D    DISPLAY "X"
      -    "TAIL" TO V
           DISPLAY V
           STOP RUN.
