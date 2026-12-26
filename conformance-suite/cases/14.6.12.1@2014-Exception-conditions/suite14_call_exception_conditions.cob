*>--- conformance-case
*> id: suite14_call_exception_conditions
*> rules: [2014-GR-14.6.12.1.5-T14.70,
*>    2014-GR-14.6.12.1.5-T14.77, 2002-GR-14.8.4.3-3]
*> accept: [2002, 2014]
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
      *> The exception conditions of a CALL statement that is not
      *> successful, handled by a declarative (§2014:14.9.4.3,
      *> §2023:14.9.4.4 GR3): no such program, a null program-pointer,
      *> one argument for two formal parameters, and a call of the active
      *> program S14CEXM, which is not recursive. Control then goes to
      *> the end of the CALL statement and the NOT ON EXCEPTION phrase is
      *> not executed. The other effects of the statement are the
      *> implementor's, so the arguments are not shown.
       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CEXM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4).
       01 R PIC 9(4).
       01 PP USAGE PROGRAM-POINTER.
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H-PROG SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM.
       H-PROG-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M.
           MOVE "ABCD" TO X MOVE 1234 TO R
           CALL "S14CEXO" USING X RETURNING R
               NOT ON EXCEPTION DISPLAY "NOT-ON-EXCEPTION"
           END-CALL
           MOVE R TO R-E
           DISPLAY "CONTROL X=" X " R=" R-E
           MOVE "ABCD" TO X MOVE 1234 TO R
           CALL "S14CEXN" USING X RETURNING R
               NOT ON EXCEPTION DISPLAY "NOT-ON-EXCEPTION"
           END-CALL
           DISPLAY "AFTER NOT-FOUND"
           MOVE "ABCD" TO X MOVE 1234 TO R
           SET PP TO NULL
           CALL PP USING X RETURNING R
               NOT ON EXCEPTION DISPLAY "NOT-ON-EXCEPTION"
           END-CALL
           DISPLAY "AFTER PTR-NULL"
           MOVE "ABCD" TO X MOVE 1234 TO R
           CALL "S14CEXA" USING X RETURNING R
               NOT ON EXCEPTION DISPLAY "NOT-ON-EXCEPTION"
           END-CALL
           DISPLAY "AFTER ARG-MISMATCH"
           CALL "S14CEXR"
           DISPLAY "END " FUNCTION EXCEPTION-STATUS
           STOP RUN.
       END PROGRAM S14CEXM.

       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CEXO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC X(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-A RETURNING L-R.
       P.
           DISPLAY "CALLED-RAN"
           MOVE "ZZZZ" TO L-A MOVE 9 TO L-R
           GOBACK.
       END PROGRAM S14CEXO.

       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CEXA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC X(4).
       01 L-B PIC X(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-A L-B RETURNING L-R.
       P.
           DISPLAY "MISMATCH-RAN"
           MOVE "ZZZZ" TO L-A MOVE 9 TO L-R
           GOBACK.
       END PROGRAM S14CEXA.

       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CEXR.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H-RB SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM.
       H-RB-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       P.
           CALL "S14CEXM"
               NOT ON EXCEPTION DISPLAY "NOT-ON-EXCEPTION"
           END-CALL
           DISPLAY "AFTER RECURSIVE-CALL"
           GOBACK.
       END PROGRAM S14CEXR.
