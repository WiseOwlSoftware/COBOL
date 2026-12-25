      *>--- conformance-case
      *> id: figurative_constants_in_a_national_context
      *> rules: [2002-GR-8.3.1.2.5.3-1, 2014-GR-8.3.1.2.5.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.5.3 GR1: "When a figurative constant is used in a
      *> context requiring national characters, the figurative constant
      *> represents a national character value." ZERO, SPACE and QUOTE
      *> represent the characters 0, space and ". Each is moved to a
      *> national item, which then equals the national literal of these
      *> characters, and is compared with a national item.
      *> Fails if the constant is moved or compared with the
      *> alphanumeric representation of the characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIGNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC N(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"XYZ" TO A
           MOVE ZERO TO A
           IF A = N"000" DISPLAY "ZERO MOVED"
           ELSE DISPLAY "ZERO WRONG" END-IF
           MOVE QUOTE TO A
           IF A = N'"""' DISPLAY "QUOTE MOVED"
           ELSE DISPLAY "QUOTE WRONG" END-IF
           MOVE SPACE TO A
           IF A = N"   " DISPLAY "SPACE MOVED"
           ELSE DISPLAY "SPACE WRONG" END-IF
           MOVE N"000" TO A
           IF A = ZERO AND A NOT = QUOTE AND A NOT = SPACE
               DISPLAY "ZERO COMPARED"
           ELSE DISPLAY "ZERO COMPARED WRONG" END-IF
           MOVE N'"""' TO A
           IF A = QUOTE AND A NOT = ZERO AND A NOT = SPACE
               DISPLAY "QUOTE COMPARED"
           ELSE DISPLAY "QUOTE COMPARED WRONG" END-IF
           STOP RUN.
