      *>--- conformance-case
      *> id: strong02_condition_raised_within_a_validate
      *> rules: [2002-GR-14.8.46.3-6, 2014-GR-14.9.46.3-6]
      *> accept: [2002, 2014]
      *> requires: [A.3-46, A.4.12, A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:14.8.46.3 GR6, the same at §2014:14.9.46.3 GR6: "If,
      *> during the execution of these stages a fatal exception
      *> condition other than EC-DATA-INCOMPATIBLE is set to exist, the
      *> execution of the VALIDATE statement ceases and control
      *> proceeds as defined for fatal exception conditions." And: "If
      *> a non-fatal exception condition is raised, it is processed as
      *> defined for non-fatal exception conditions, and, upon
      *> completion of exception processing, if any, execution
      *> continues as if the exception condition had not been set to
      *> exist."
      *> The INVALID clauses are evaluated in the fourth stage, for A
      *> before B and for C before D. The function that the clause of A
      *> references propagates a user-defined condition, which is
      *> nonfatal: its exception procedure runs, and the clause of B is
      *> evaluated too. The clause of C has a subscript out of range,
      *> which is fatal: the clause of D is not evaluated.
      *> Fails if the first condition ends the VALIDATE (no FUNCTION 2)
      *> or the second does not (FUNCTION 4).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S02VGIV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9.
       01 R PIC 9.
       PROCEDURE DIVISION USING N RETURNING R RAISING EC-USER-A.
       P1.
           MOVE N TO R
           EVALUATE N
               WHEN 1 DISPLAY "FUNCTION 1"
               WHEN 2 DISPLAY "FUNCTION 2"
               WHEN OTHER DISPLAY "FUNCTION 4"
           END-EVALUATE
           IF N = 1
               GOBACK RAISING EXCEPTION EC-USER-A
           END-IF
           GOBACK.
       END FUNCTION S02VGIV.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02VCON.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION S02VGIV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TAB.
          05 T-E PIC 9 OCCURS 3 TIMES VALUE 1.
       01 I PIC 9 VALUE 9.
       01 REC1.
          05 A PIC 9 VALUE 5 INVALID WHEN S02VGIV (1) = 7.
          05 B PIC 9 VALUE 5 INVALID WHEN S02VGIV (2) = 2.
       01 REC2.
          05 C PIC 9 VALUE 5 INVALID WHEN T-E (I) = 7.
          05 D PIC 9 VALUE 5 INVALID WHEN S02VGIV (4) = 4.
       01 ST-B PIC X VALUE "-" VALIDATE-STATUS IS "R"
              WHEN ERROR ON RELATION FOR B.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-A.
       D-1-P.
           DISPLAY "NONFATAL CONDITION".
       D-2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D-2-P.
           DISPLAY "FATAL CONDITION"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       >>TURN EC-USER-A EC-BOUND-SUBSCRIPT CHECKING ON
       MAIN-P.
           DISPLAY "FIRST VALIDATE"
           VALIDATE REC1
           DISPLAY "STATUS OF B " ST-B
           DISPLAY "SECOND VALIDATE"
           VALIDATE REC2
           DISPLAY "END"
           STOP RUN.
       END PROGRAM S02VCON.
