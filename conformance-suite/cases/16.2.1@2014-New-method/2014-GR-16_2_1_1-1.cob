      *>--- conformance-case
      *> id: 2014-GR-16_2_1_1-1
      *> rules: [2014-GR-16.2.1.1-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:16.2.1.1 GR1 (New method). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r26 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. T076C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "t076new.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 T.
          05 TE PIC X(2) OCCURS 3 VALUE "ab".
       01 P USAGE POINTER.
       01 O USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY T
           IF P = NULL
               DISPLAY "P NULL"
           ELSE
               DISPLAY "P SET"
           END-IF
           IF O = NULL
               DISPLAY "O NULL"
           ELSE
               DISPLAY "O SET"
           END-IF.
       END METHOD SHOW.
       METHOD-ID. CHANGE.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 L PIC X.
       PROCEDURE DIVISION.
           MOVE "zz" TO TE (2)
           SET P TO ADDRESS OF L
           SET O TO SELF
           OPEN OUTPUT F
           DISPLAY "OPEN " FS.
       END METHOD CHANGE.
       METHOD-ID. SHUT.
       PROCEDURE DIVISION.
           CLOSE F
           DISPLAY "CLOSE " FS.
       END METHOD SHUT.
       END OBJECT.
       END CLASS T076C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T076M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T076C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE T076C.
       01 O2 USAGE OBJECT REFERENCE T076C.
       PROCEDURE DIVISION.
           INVOKE T076C "New" RETURNING O1
           INVOKE O1 "CHANGE"
           INVOKE O1 "SHOW"
           INVOKE T076C "New" RETURNING O2
           INVOKE O2 "SHOW"
           INVOKE O2 "SHUT"
           INVOKE O1 "SHUT"
           STOP RUN.
       END PROGRAM T076M.
