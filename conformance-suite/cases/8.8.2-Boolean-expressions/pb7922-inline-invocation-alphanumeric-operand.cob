      *>--- conformance-case
      *> id: pb7922-inline-invocation-alphanumeric-operand
      *> rules: [SR-8.8.2-p1, 2002-SR-8.8.2-p1]
      *> source-format: fixed
      *>---
      *> The refusal beside pb7922-inline-invocation-boolean-operand.
      *> ISO §2023:8.8.2: the identifier of a boolean expression
      *> references a boolean data item; the method's returning item
      *> is alphanumeric.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7922KB.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETB.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X.
       PROCEDURE DIVISION RETURNING R.
           MOVE "1" TO R.
       END METHOD GETB.
       END FACTORY.
       END CLASS PB7922KB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7922PB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7922KB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K USAGE OBJECT REFERENCE FACTORY OF PB7922KB.
       01  B PIC 1 VALUE B"0".
       PROCEDURE DIVISION.
           SET K TO PB7922KB
           COMPUTE B = B-NOT K :: "GETB"
           STOP RUN.
       END PROGRAM PB7922PB.
