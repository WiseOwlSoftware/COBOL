      *>--- conformance-case
      *> id: GR-8_5_2_7-p1
      *> rules: [GR-8.5.2.7-p1, GR-8.5.2.15-p1, 2014-GR-8.5.2.6-p1,
      *>    2014-GR-8.5.2.13-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.7 (GR-8.5.2.7-p1): "An elementary data item
      *> explicitly or implicitly described as usage function-pointer
      *> is of category function-pointer."
      *> A pointer item whose usage comes from a TYPE clause is of
      *> that category: INITIALIZE REPLACING reaches it, else NE
      *> prints.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FPIDBL.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A-ARG PIC 9(4).
       01  A-RES PIC 9(4).
       PROCEDURE DIVISION USING A-ARG RETURNING A-RES.
           COMPUTE A-RES = A-ARG * 2
           GOBACK.
       END FUNCTION FPIDBL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPIMPL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FPIDBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FT      TYPEDEF USAGE FUNCTION-POINTER TO FPIDBL.
       01  F0      TYPE FT.
       01  F1      TYPE FT.
       01  GT      TYPEDEF STRONG.
           05  Q1 TYPE FT.
           05  Q2 TYPE FT.
       01  G       TYPE GT.
       01  PT      TYPEDEF USAGE PROGRAM-POINTER.
       01  R0      TYPE PT.
       01  HT      TYPEDEF STRONG.
           05  H3 TYPE PT.
       01  H       TYPE HT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET F0 TO ADDRESS OF FUNCTION FPIDBL
           INITIALIZE G REPLACING FUNCTION-POINTER BY F0
           SET F1 TO Q1 OF G
           IF F1 = Q2 OF G AND F1 NOT = NULL
               DISPLAY "FUNCTION EQ"
           ELSE
               DISPLAY "FUNCTION NE"
           END-IF
           SET R0 TO ADDRESS OF PROGRAM "FPIMPL"
           INITIALIZE H REPLACING PROGRAM-POINTER BY R0
           IF H3 OF H = R0 AND H3 OF H NOT = NULL
               DISPLAY "PROGRAM EQ"
           ELSE
               DISPLAY "PROGRAM NE"
           END-IF
           STOP RUN.
