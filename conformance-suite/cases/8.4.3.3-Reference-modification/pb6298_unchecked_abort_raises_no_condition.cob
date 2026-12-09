*>--- conformance-case
*> id: pb6298_unchecked_abort_raises_no_condition
*> rules: [GR-8.4.3.3.4-5]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6298 - a violation whose checking is NOT enabled raises no exception condition,
      *> so an ENCLOSING or ACTIVATING element that has checking enabled never sees one.
      *>   cite.py: OK 14.6.13.1.1 "If no exception is detected during the execution of a statement
      *>   or if checking for an exception that occurs is not enabled, no exception condition is
      *>   raised".
      *>   Nothing was raised in SUB (checking is off there), so nothing propagates to MAIN, whose
      *>   CALL statement has the name enabled: no condition exists for its guard to select.
      *>   cite.py: OK 14.6.13.1.3 GR8 "If checking for the exception condition is not enabled, the
      *>   implementor defines whether or not execution will continue".
      *> MAIN enables EC-BOUND-REF-MOD (the CALL statement is its activating element, with a USE
      *> declarative that would RESUME AT NEXT STATEMENT); SUB does not, and its MOVE WS2(Z:1)
      *> with Z = 0 breaks 8.4.3.3.4 GR5 b) (leftmost position less than 1). The standard names no
      *> outcome for the unchecked violation, so the implementor-defined one here is to END the run
      *> unit (docs/CONFORMANCE.md, the pointer and reference-modification determinations).
      *> Expected: "BEFORE CALL" is displayed, then the run unit ends. The declarative's
      *> "HANDLED" and the "AFTER CALL" a RESUME would reach are NEVER displayed: the defect ran the
      *> declarative for a condition that was never raised in any element, then continued.
      *> Each leg fails alone: the declarative text appears if the stop names the condition to
      *> MAIN's guard; AFTER CALL appears if anything resumes or the violation is ignored.
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6298MAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS PIC X(4) VALUE "ABCD".
       01 N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       H-P.
           DISPLAY "HANDLED " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "BEFORE CALL"
           CALL "P6298SUB" USING WS(1:N)
           DISPLAY "AFTER CALL"
           STOP RUN.
       END PROGRAM P6298MAIN.

       >>TURN EC-BOUND-REF-MOD CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6298SUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS2 PIC X(4) VALUE "WXYZ".
       01 Y PIC X.
       01 Z PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 L PIC X.
       PROCEDURE DIVISION USING L.
       SUB-P.
           MOVE WS2(Z:1) TO Y
           DISPLAY "SUB CONTINUED"
           GOBACK.
       END PROGRAM P6298SUB.
