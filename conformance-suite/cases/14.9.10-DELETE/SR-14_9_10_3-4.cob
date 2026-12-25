      *>--- conformance-case
      *> id: SR-14_9_10_3-4
      *> rules: [SR-14.9.10.3-4]
      *> accept: {from: 2023}
      *> requires: [A.3-31]
      *> source-format: fixed
      *>---
      *> §2023:14.9.10.3 SR4 (DELETE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.10.4 GR20) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The rule names imperative-statement-1 of an exception-checking
      *> PERFORM: DELETE FILE of two files stands in an in-line PERFORM
      *> without a WHEN phrase and in a WHEN phrase, and deletes both.
      *> A compiler that refuses it anywhere between PERFORM and
      *> END-PERFORM does not translate the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELPERF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DELTEST.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "DELTEST2.DAT" FILE STATUS IS S2.
           SELECT F3 ASSIGN TO "DELTEST3.DAT" FILE STATUS IS S3.
           SELECT F4 ASSIGN TO "DELTEST4.DAT" FILE STATUS IS S4.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       FD F2.
       01 F2-REC PIC X(10).
       FD F3.
       01 F3-REC PIC X(10).
       FD F4.
       01 F4-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 S2 PIC XX.
       01 S3 PIC XX.
       01 S4 PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           CLOSE F1
           PERFORM
               DELETE FILE F1
               DISPLAY "IN BODY"
             WHEN EC-I-O
               DISPLAY "I-O EXCEPTION"
           END-PERFORM
           DISPLAY "AFTER"
           OPEN OUTPUT F2 F3
           CLOSE F2 F3
           PERFORM 1 TIMES
               DELETE FILE F2 F3
           END-PERFORM
           DISPLAY "IN LINE " S2 " " S3
           OPEN OUTPUT F2 F3 F4
           CLOSE F2 F3 F4
           OPEN INPUT F4
           PERFORM
               READ F4
             WHEN EC-I-O
               DISPLAY "WHEN " S4
               DELETE FILE F2 F3
           END-PERFORM
           CLOSE F4
           DISPLAY "IN WHEN " S2 " " S3
           STOP RUN.
