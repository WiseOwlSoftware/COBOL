*>--- conformance-case
*> id: pb8044_set_size_resume_next_statement
*> rules: [GR-14.9.39.4-37, GR-14.9.39.4-38]
*> accept: {from: 2023}
*> requires: [A.4.5, A.4.12]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB8044. 14.9.39.4 GR38: "if arithmetic-expression-5 evaluates to a number that is greater than the maximum size of
      *> data-name-3, the length of data-name-3 is set to the maximum size allowed and an EC-STORAGE-NOT-AVAIL exception
      *> condition is set to exist". GR37: for a value that is not a nonnegative number "the length of data-name-3 is set to 0
      *> and an EC-STORAGE-NOT-AVAIL exception condition is set to exist". The length is set first, so the declarative
      *> sees it, and RESUME AT NEXT STATEMENT, or RESUME AT a procedure-name, does not undo it.
      >>TURN EC-STORAGE-NOT-AVAIL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8044SR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH LIMIT IS 5.
       01 N PIC S9(2).
       01 L PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-STORAGE-NOT-AVAIL.
       H-P.
           MOVE FUNCTION LENGTH(D) TO L
           DISPLAY "IN " L
           IF N = 8
               RESUME AT GO-ON
           END-IF
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           MOVE "ABC" TO D
           MOVE 9 TO N
           SET SIZE OF D TO N
           DISPLAY "HIGH [" D "]"
           MOVE "ABC" TO D
           MOVE -1 TO N
           SET SIZE OF D TO N
           DISPLAY "NEG [" D "]"
           MOVE "ABC" TO D
           MOVE 8 TO N
           SET SIZE OF D TO N
           DISPLAY "NOT REACHED".
       GO-ON.
           DISPLAY "PROC [" D "]"
           STOP RUN.
