      *>--- conformance-case
      *> id: suite23_push_all_pop_all_between_clauses
      *> rules: [SR-7.3.20.3-3, SR-7.3.22.3-3, FMT-7.3.20.2,
      *>    FMT-7.3.22.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.22.2 and §2023:7.3.20.2: PUSH and POP take {
      *> directive-name | ALL }.
      *> §2023:7.3.20.3 SR3: "If ALL is specified, the POP directive
      *> shall be specified only in a compilation unit, between clauses
      *> in divisions other than the procedure division, and between
      *> statements in the procedure division." §2023:7.3.22.3 SR3 says
      *> it of PUSH.
      *> PUSH ALL and POP ALL stand between two clauses of a data
      *> description entry and between two statements, and PUSH and POP
      *> of DEFINE beside them. The variable V has its first value
      *> again after each POP.
      *> Fails if one of the places or operands is refused, or if ALL
      *> or the name leaves the value of V as the second DEFINE set it.
       >>DEFINE V AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23PALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X(7)
       >>PUSH ALL
       >>DEFINE V AS 2 OVERRIDE
       >>POP ALL
       >>IF V = 1
           VALUE "CLAUSES".
       >>ELSE
           VALUE "WRONG".
       >>END-IF
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY W-A
       >>PUSH ALL
       >>DEFINE V AS 3 OVERRIDE
       >>IF V = 3
           DISPLAY "PUSHED"
       >>END-IF
       >>POP ALL
       >>IF V = 1
           DISPLAY "STATEMENTS"
       >>ELSE
           DISPLAY "WRONG"
       >>END-IF
       >>PUSH DEFINE
       >>DEFINE V AS 4 OVERRIDE
       >>POP DEFINE
       >>IF V = 1
           DISPLAY "DEFINE"
       >>ELSE
           DISPLAY "WRONG"
       >>END-IF
           STOP RUN.
