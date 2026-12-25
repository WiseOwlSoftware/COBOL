      *>--- conformance-case
      *> id: national-of-with-a-numeric-edited-substitute
      *> rules: [AR-15.66.3-2, 2014-AR-15.61.2-2,
      *>    2002-AR-15.53.2-2]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "The argument rule states the number, class, category
      *>    or type of an argument, and SR8 of the function-identifier
      *>    sends to it"}
      *> control:
      *>    national-of-with-a-numeric-edited-substitute-control
      *> source-format: fixed
      *>---
      *> §2023:15.66.3 AR2: "Argument-2 shall be of category national
      *> and shall be one character in length" (§2014:15.61.2 AR2,
      *> §2002:15.53.2 AR2). SUBST is of usage national and one position
      *> long; its picture Z makes its class national and its category
      *> numeric-edited. Fails if the compiler asks for the class of
      *> argument-2 instead of its category.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M10NATF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SUBST PIC Z USAGE NATIONAL.
       01  N PIC N(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO SUBST
<<         MOVE FUNCTION NATIONAL-OF ("ABC" SUBST) TO N
           IF N = N"ABC" DISPLAY "ABC" ELSE DISPLAY "OTHER" END-IF
           STOP RUN.
