      *>--- conformance-case
      *> id: 2002-GR-9_1_12-T1_4
      *> rules: [2002-GR-9.1.12-T1.4, 2014-GR-9.1.12-p4,
      *>    2014-GR-9.1.12-T1.3]
      *> accept: [2002, 2014]
      *> requires: [A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12 Table 1 row 4 (Files). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> 9.1.12 Table 1: EC-I-O-LOGIC-ERROR | '4'; READ on an unopened
      *> file is an improper sequence of I-O operations, so the status
      *> begins with 4 and the declarative runs; what the text leaves to
      *> the implementor, which this test does not show: 9.1.12 p3: for
      *> status beginning 3 or 4 'the implementor determines what action
      *> is taken after the execution of any applicable USE EXCEPTION
      *> procedure... may either continue or terminate the run unit'; so
      *> 'AFTER 4' is not required; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> Portable form: after the USE procedure of a fatal condition the
      *> implementor may continue or terminate the run unit (§2002:9.1.12
      *> p3), so the procedure ends with RESUME AT NEXT STATEMENT, whose
      *> transfer of control §2002:14.8.31.3 GR2 defines.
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
