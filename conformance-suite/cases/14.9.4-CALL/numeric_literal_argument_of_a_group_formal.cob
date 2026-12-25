      *>--- conformance-case
      *> id: numeric_literal_argument_of_a_group_formal
      *> rules: [GR-14.9.4.4-8, 2014-GR-14.9.4.3-8,
      *>    2002-GR-14.8.4.3-8, 2002-GR-14.8.22.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.4 GR8 (§2014:14.9.4.3 GR8, §2002:14.8.4.3 GR8,
      *> §2002:14.8.22.3 GR4): "An argument that consists merely of a
      *> single identifier or literal is regarded as an identifier or
      *> literal rather than an arithmetic or boolean expression." The
      *> formal parameter is an alphanumeric group, so the rules of a
      *> MOVE statement hold for an argument passed by content
      *> (§2002:14.7.1.1). A MOVE of an integer literal to a group is
      *> legal; a MOVE has no arithmetic expression as the sending
      *> operand. Fails if the literal is taken as an arithmetic
      *> expression: the statements are then refused.
       IDENTIFICATION DIVISION.
       CLASS-ID. X5NLC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-GROUP.
       DATA DIVISION.
       LINKAGE SECTION.
       01  G.
           05  G-A PIC X.
           05  G-B PIC X.
       PROCEDURE DIVISION USING G.
           DISPLAY "INVOKE " G-A "-" G-B.
       END METHOD SHOW-GROUP.
       END FACTORY.
       END CLASS X5NLC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X5NLP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS X5NLC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "X5NLS" AS NESTED USING BY CONTENT 12
           CALL "X5NLS" AS NESTED USING 34
           INVOKE X5NLC "SHOW-GROUP" USING BY CONTENT 56
           INVOKE X5NLC "SHOW-GROUP" USING 78
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X5NLS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  G.
           05  G-A PIC X.
           05  G-B PIC X.
       PROCEDURE DIVISION USING G.
       SUB-PARA.
           DISPLAY "CALL " G-A "-" G-B.
           EXIT PROGRAM.
       END PROGRAM X5NLS.
       END PROGRAM X5NLP.
