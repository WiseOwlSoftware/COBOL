      *>--- conformance-case
      *> id: 2014-SR-9_3_9-p5-2
      *> rules: [2014-SR-9.3.9-p5]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.3.9 p5 (Objects). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r31 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       CLASS-ID. P1 INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "ref086a.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 W1 PIC X(5) VALUE "SUPER".
       01 W2 PIC 9(3) VALUE 7.
       01 W3 PIC X VALUE "A".
          88 C3 VALUE "A".
       01 W4 CONSTANT AS 12.
       01 W5 TYPEDEF PIC X(2).
       01 W6.
          05 W7 PIC X OCCURS 3 INDEXED BY W8.
       01 PRP PIC X(3) PROPERTY VALUE "PSU".
       PROCEDURE DIVISION.
       METHOD-ID. SHOWP.
       PROCEDURE DIVISION.
       P-A.
           DISPLAY W1
           IF C3 DISPLAY "C3" END-IF.
       END METHOD SHOWP.
       METHOD-ID. WRP.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "AAAA" TO F1-REC
           WRITE F1-REC
           CLOSE F1.
       END METHOD WRP.
       END OBJECT.
       END CLASS P1.
       CLASS-ID. P2 INHERITS P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET W6 IS NATIVE
           CLASS W3 IS "0" THRU "9".
       REPOSITORY.
           CLASS P1.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "ref086b.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 W1 PIC X(6).
       WORKING-STORAGE SECTION.
       01 W2 TYPEDEF PIC X(4).
       01 F1-REC TYPE W2 VALUE "SUBR".
       01 W4.
          05 W5 PIC 9 OCCURS 2 INDEXED BY W7.
       01 X1 PIC X VALUE "5".
          88 W8 VALUE "5".
       01 C3 CONSTANT AS "KON".
       PROCEDURE DIVISION.
       METHOD-ID. SHOWC.
       PROCEDURE DIVISION.
       P-A SECTION.
       P-B.
           DISPLAY F1-REC " " C3
           IF W8 DISPLAY "W8" END-IF
           IF X1 IS W3 DISPLAY "CLS" END-IF
           SET W7 TO 2
           MOVE 9 TO W5 (W7)
           IF W5 (2) = 9 DISPLAY "9" END-IF
           OPEN OUTPUT F1
           MOVE "BBBBBB" TO W1
           WRITE W1
           CLOSE F1
           INVOKE SELF "WRP"
           OPEN INPUT F1
           READ F1 AT END DISPLAY "EOF" END-READ
           DISPLAY W1
           CLOSE F1
           INVOKE SELF "SHOWP"
           PERFORM PRP
           EXIT METHOD.
       PRP.
           DISPLAY "PRP PARA".
       END METHOD SHOWC.
       END OBJECT.
       END CLASS P2.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P2
           PROPERTY PRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K OBJECT REFERENCE P2.
       PROCEDURE DIVISION.
           INVOKE P2 "NEW" RETURNING K
           INVOKE K "SHOWC"
           DISPLAY PRP OF K
           STOP RUN.
       END PROGRAM MAINP.
