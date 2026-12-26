      *>--- conformance-case
      *> id: perform-after-condition-true-at-once-85
      *> rules: [1985-GR-VI.6.21.4-10]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.4 GR10d 1, two identifiers, TEST BEFORE: "if
      *> false, condition-2 is evaluated. If condition-2 is false, the
      *> specified set of statements is executed once".
      *> When condition-2 is true, identifier-2 is augmented first and
      *> identifier-5 is set after it, from the new value here.
      *> A = 1: B is 1 and 2: 11, 12. A := 2, B := 2: 22. A := 3,
      *> B := 3: condition-2, B > 2, is true when it is first evaluated,
      *> so SHOW-PARA is not executed and A is augmented; A = 4, B = 4
      *> the same. A := 5, B := 5: condition-1 is true.
      *> Fails (33, 44) if the AFTER level executes the range once
      *> before it tests condition-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AFTATON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 0.
       01  B PIC 9 VALUE 0.
       01  A-E PIC X.
       01  B-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM SHOW-PARA
               VARYING A FROM 1 BY 1 UNTIL A > 4
               AFTER B FROM A BY 1 UNTIL B > 2.
           DISPLAY "END".
           PERFORM SHOW-PARA.
           STOP RUN.
       SHOW-PARA.
           MOVE A TO A-E.
           MOVE B TO B-E.
           DISPLAY A-E B-E.
