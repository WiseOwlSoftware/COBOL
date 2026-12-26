      *>--- conformance-case
      *> id: subscript_read_before_a_function_in_the_modifier
      *> rules: [2002-GR-14.5.4-p1, 2014-GR-14.6.4-p1, GR-14.6.4-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.5.4 (§2014:14.6.4, §2023:14.6.4): "If a step in the
      *> evaluation of an identifier requires evaluation of another
      *> identifier or an arithmetic expression, that evaluation is
      *> done in full before proceeding to the next step." Subscript
      *> evaluation is step 4, reference modification step 7.
      *> The function SUBSETN moves 2 to the external item N and
      *> returns 3. N is 1 before each MOVE.
      *>   E (N + 1) (FUNCTION SUBSETN : 1) is character 3 of E (2),
      *>   g; with N read after the function it is that of E (3), k.
      *>   E (N) (FUNCTION SUBSETN : 1) is character 3 of E (1), c;
      *>   with N read after the function it is that of E (2), g.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. SUBSETN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 EXTERNAL.
       LINKAGE SECTION.
       01  R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       F-P.
           MOVE 2 TO N
           MOVE 3 TO R
           GOBACK.
       END FUNCTION SUBSETN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBBMOD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION SUBSETN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 EXTERNAL.
       01  X PIC X.
       01  TBL.
           05  E PIC X(4) OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "abcdefghijkl" TO TBL
           MOVE 1 TO N
           MOVE E (N + 1) (FUNCTION SUBSETN : 1) TO X
           DISPLAY "ARITHMETIC EXPRESSION " X
           MOVE 1 TO N
           MOVE E (N) (FUNCTION SUBSETN : 1) TO X
           DISPLAY "IDENTIFIER " X
           STOP RUN.
       END PROGRAM SUBBMOD.
