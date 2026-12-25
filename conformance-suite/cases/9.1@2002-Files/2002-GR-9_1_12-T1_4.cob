      *>--- conformance-case
      *> id: 2002-GR-9_1_12-T1_4
      *> rules: [2002-GR-9.1.12-T1.4, 2014-GR-9.1.12-p4,
      *>    2014-GR-9.1.12-T1.3, 2002-GR-9.1.12-p4]
      *> accept: [2002, 2014]
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:9.1.12 Table 1 row 4: EC-I-O-LOGIC-ERROR, I-O status
      *> class 4. The file is read before it is open. The declarative
      *> displays the first digit of the I-O status, 4, and LOGIC only
      *> if EXCEPTION-STATUS returns EC-I-O-LOGIC-ERROR. A compiler
      *> that sets another exception condition, or another class of
      *> status, prints another line.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOGERR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LOGERRF"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 EX-NAME PIC X(31).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       D1-P.
           MOVE FUNCTION EXCEPTION-STATUS TO EX-NAME.
           IF EX-NAME = "EC-I-O-LOGIC-ERROR"
               DISPLAY "DECL LOGIC " FS(1:1)
           ELSE
               DISPLAY "DECL OTHER " FS(1:1)
           END-IF.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           READ F1.
           STOP RUN.
