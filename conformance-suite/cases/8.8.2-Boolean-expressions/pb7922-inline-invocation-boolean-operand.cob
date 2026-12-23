      *>--- conformance-case
      *> id: pb7922-inline-invocation-boolean-operand
      *> rules: [SR-8.8.2-p1, SR-8.4.3.1.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO §2023:8.8.2 (§2002:8.8.2) makes "an identifier
      *> referencing a boolean data item" a boolean expression. An
      *> inline method invocation is an identifier (§2023:8.4.3.1.2
      *> Format 4) that references its method's returning item, here
      *> B"1". So the COMPUTE stores 1, B-NOT gives 0, B-AND with
      *> B"1" gives 1, and the conditions of IF and EVALUATE TRUE are
      *> true.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7922KA.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETB.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC 1.
       PROCEDURE DIVISION RETURNING R.
           MOVE B"1" TO R.
       END METHOD GETB.
       END FACTORY.
       END CLASS PB7922KA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7922PA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7922KA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K USAGE OBJECT REFERENCE FACTORY OF PB7922KA.
       01  B PIC 1 VALUE B"0".
       01  BX PIC X.
       PROCEDURE DIVISION.
           SET K TO PB7922KA
           COMPUTE B = K :: "GETB"
           MOVE B TO BX
           DISPLAY "B=" BX
           COMPUTE B = B-NOT K :: "GETB"
           MOVE B TO BX
           DISPLAY "NOT=" BX
           COMPUTE B = B"1" B-AND K :: "GETB"
           MOVE B TO BX
           DISPLAY "AND=" BX
           IF K :: "GETB" DISPLAY "IF" END-IF
           EVALUATE TRUE
               WHEN K :: "GETB" DISPLAY "WHEN"
               WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
       END PROGRAM PB7922PA.
