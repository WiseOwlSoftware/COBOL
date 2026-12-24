      *>--- conformance-case
      *> id: 2014-SR-8_3_1_1_1-3
      *> rules: [2014-SR-8.3.1.1.1-3, 2014-SR-8.3.1.1.1-p3]
      *> accept: [2014]
      *> requires: [2014-A.3-34]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.3.1.1.1 SR3 (COBOL words). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. S6BOX AS "S6BOX" INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMOUNT PIC 9(3) VALUE 100 PROPERTY.
       END OBJECT.
       END CLASS S6BOX.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6SHARE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BOXY AS "S6BOX"
           PROPERTY AMOUNT AS "AMOUNT".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "s6share.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS KN SOURCE IS IX-B IX-A.
           SELECT SQ ASSIGN TO "s6share2.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-A    PIC X(2).
          05 IX-B    PIC X(2).
       FD SQ.
       01 CR PIC X.
       WORKING-STORAGE SECTION.
       01 B USAGE OBJECT REFERENCE BOXY.
       01 G1.
          05 AMOUNT PIC 9(3) VALUE 7.
       01 G2.
          05 KN     PIC X VALUE "K".
       01 CR CONSTANT AS 5.
       01 E1 PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE BOXY "NEW" RETURNING B
           MOVE AMOUNT OF B TO E1
           DISPLAY "PROP=" E1
           MOVE AMOUNT OF G1 TO E1
           DISPLAY "DATA=" E1
           OPEN OUTPUT SQ
           MOVE "R" TO CR OF SQ
           DISPLAY "REC=" CR OF SQ
           CLOSE SQ
           OPEN OUTPUT IXF
           MOVE "AABB" TO IX-REC
           WRITE IX-REC
           CLOSE IXF
           OPEN INPUT IXF
           MOVE "BBAA" TO IX-REC
           MOVE "AA" TO IX-A MOVE "BB" TO IX-B
           READ IXF KEY IS KN IN IXF
           END-READ
           DISPLAY "KEY=" IX-REC
           CLOSE IXF
           DISPLAY "KN=" KN OF G2
           STOP RUN.
       END PROGRAM S6SHARE.
