      *>--- conformance-case
      *> id: validate_status_set_after_relation_validation
      *> rules: [GR-13.18.62.4-1, 2014-GR-13.18.62.3-1,
      *>    2002-GR-13.16.60.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.60.3 GR1 (§2014:13.18.62.3 GR1, §2023:13.18.62.4
      *> GR1): "The VALIDATE-STATUS clause takes effect during the
      *> final, error indication stage".
      *> A is X and fails format validation, the first stage. S1, the
      *> status item of A, takes E in the fifth stage. The INVALID
      *> condition of B asks for S1 in the fourth stage, relation
      *> validation, where S1 still has the value it had before the
      *> statement: "-" in the first VALIDATE, so B is valid and S2
      *> takes V; E in the second one, so B is invalid on relation and
      *> S2 takes R.
      *> Fails if S1 takes E as soon as format validation finds the
      *> error: the first line is ER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTFINAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S1 PIC X VALUE "-"
           VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT FOR A.
       01  REC.
           05  A PIC 9.
           05  B PIC 9 INVALID WHEN S1 = "E".
       01  S2 PIC X VALUE "-"
           VALIDATE-STATUS IS "R" WHEN ERROR ON RELATION FOR B
           VALIDATE-STATUS IS "V" WHEN NO ERROR FOR B.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "X5" TO REC
           VALIDATE REC
           DISPLAY "FIRST " S1 S2
           VALIDATE REC
           DISPLAY "SECOND " S1 S2
           STOP RUN.
