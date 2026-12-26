      *>--- conformance-case
      *> id: variable_used_in_the_text_that_follows
      *> rules: [2002-GR-7.2.9.3-1, 2014-GR-7.3.9.3-1, GR-7.3.11.4-1,
      *>    2014-FMT-7.3.10.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:7.2.9.3 GR1: after its DEFINE a compilation variable
      *> "may be used in the compilation group in any compiler
      *> directive where a literal of the category associated with
      *> the name is permitted, in a defined condition, or in a
      *> constant entry where the FROM phrase is specified". SIZ is
      *> 3 and NAM is "AB".
      *> A defined condition before the DEFINE is false, and after
      *> it true. The relation of an IF directive, an EVALUATE
      *> directive (WHEN 3), the WHEN phrase of another and the expression of another DEFINE
      *> (SIZ * 2 + 1 = 7) use the value. The constant entries take
      *> 3, AB and 7: a table of 3 letters, AB and 7. The second
      *> program of the group, after the first, uses them still.
      *> Fails if the variable is not known in one of the places or
      *> ends with the first program.
           >>IF SIZ IS DEFINED
           >>DEFINE EARLY AS 1
           >>END-IF
           >>DEFINE SIZ AS 3
           >>DEFINE NAM AS "AB"
           >>DEFINE BIG AS SIZ * 2 + 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C-SIZ CONSTANT FROM SIZ.
       01  C-NAM CONSTANT FROM NAM.
       01  V-NAM PIC X(2) VALUE C-NAM.
       01  C-BIG CONSTANT FROM BIG.
       01  T PIC X(C-SIZ) VALUE ALL "Z".
       01  T-L PIC X(C-BIG) VALUE ALL "Y".
       PROCEDURE DIVISION.
       MAIN-PARA.
           >>IF EARLY IS DEFINED
           DISPLAY "WRONG: DEFINED BEFORE"
           >>ELSE
           DISPLAY "NOT DEFINED BEFORE"
           >>END-IF
           >>IF SIZ IS DEFINED AND SIZ = 3
           DISPLAY "DEFINED AS 3"
           >>ELSE
           DISPLAY "WRONG: NOT 3"
           >>END-IF
           >>EVALUATE SIZ
           >>WHEN 2
           DISPLAY "WRONG: WHEN 2"
           >>WHEN 3
           DISPLAY "WHEN 3"
           >>END-EVALUATE
           >>EVALUATE 3
           >>WHEN SIZ
           DISPLAY "OBJECT IS 3"
           >>WHEN OTHER
           DISPLAY "WRONG: OBJECT"
           >>END-EVALUATE
           DISPLAY "<" T "> <" V-NAM "> <" T-L ">"
           CALL "DEFUSE2"
           STOP RUN.
       END PROGRAM DEFUSE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFUSE2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D-NAM CONSTANT FROM NAM.
       01  V-NAM PIC X(2) VALUE D-NAM.
       PROCEDURE DIVISION.
       SUB-PARA.
           >>IF NAM = "AB"
           DISPLAY "SECOND PROGRAM " V-NAM
           >>ELSE
           DISPLAY "WRONG: SECOND PROGRAM"
           >>END-IF
           EXIT PROGRAM.
       END PROGRAM DEFUSE2.
