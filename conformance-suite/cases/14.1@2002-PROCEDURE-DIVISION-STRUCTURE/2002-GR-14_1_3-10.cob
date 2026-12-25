      *>--- conformance-case
      *> id: 2002-GR-14_1_3-10
      *> rules: [2002-GR-14.1.3-10, 2002-SR-14.8.4.2-19,
      *>    2014-GR-14.2.3-10, GR-14.2.3-10, 2002-SR-14.7.1.2.2-L2.2,
      *>    2014-SR-14.8.1.2.2-L2.2, SR-14.9.4.3-22]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.1.3 GR10: for an argument passed by value "The
      *> allocated record is a data item of the same description as
      *> the formal parameter", and the argument is moved to it by "a
      *> COMPUTE statement without the ROUNDED phrase" when the
      *> formal parameter is numeric and by "a SET statement" when it
      *> is of class object or pointer. 12.99 and 5.67 reach a formal
      *> of three integer positions as 12 and 5 and a formal with one
      *> decimal place as 12.9 and 5.6: truncated, never rounded, and
      *> never read by the argument's own description. The pointer
      *> reaches its formal as an address. The formals are the called
      *> program's own record, so what it stores in them leaves the
      *> arguments unchanged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BYVALCNV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99V99 VALUE 12.99.
       01 B PIC 9V99 VALUE 5.67.
       01 A-E PIC Z9.99.
       01 T PIC X(4) VALUE "TEXT".
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ADDRESS OF T
           CALL "BYVALSUB" AS NESTED USING BY VALUE A A P
           CALL "BYVALSUB" AS NESTED USING BY VALUE B B P
           MOVE A TO A-E
           DISPLAY "ARGUMENT " A-E
           IF P = NULL
               DISPLAY "POINTER LOST"
           ELSE
               DISPLAY "POINTER KEPT"
           END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BYVALSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC ZZ9.
       01 E2 PIC Z9.9.
       LINKAGE SECTION.
       01 L1 PIC 9(3).
       01 L2 PIC 9(2)V9.
       01 LP USAGE POINTER.
       01 LT PIC X(4) BASED.
       PROCEDURE DIVISION USING BY VALUE L1 L2 LP.
       SUB-PARA.
           MOVE L1 TO E1
           MOVE L2 TO E2
           SET ADDRESS OF LT TO LP
           DISPLAY "FORMAL " E1 " " E2 " " LT
           MOVE 1 TO L1
           MOVE 1 TO L2
           SET LP TO NULL
           EXIT PROGRAM.
       END PROGRAM BYVALSUB.
       END PROGRAM BYVALCNV.
