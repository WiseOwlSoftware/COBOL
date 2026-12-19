      *>--- conformance-case
      *> id: 2002-GR-9_1_1-p4
      *> rules: [2002-GR-9.1.1-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.1 p4 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: The suite's
      *> portability rules forbid DISPLAY of an unedited numeric item;
      *> WS-N is PIC 9. 14.9.11.4 GR1 leaves its displayed form to the
      *> implementor; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PHYSREC2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PHYSREC2.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           BLOCK CONTAINS 3 RECORDS.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS  PIC XX.
       01  WS-I   PIC 9 VALUE 0.
       01  WS-N   PIC 9 VALUE 0.
       01  WS-NE  PIC Z9.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
               MOVE SPACES TO F1-REC
               STRING "REC" WS-I DELIMITED BY SIZE INTO F1-REC
               WRITE F1-REC
           END-PERFORM
           CLOSE F1
           OPEN INPUT F1
           PERFORM UNTIL WS-EOF = "Y"
               READ F1
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-N
                       DISPLAY F1-REC(1:4)
               END-READ
           END-PERFORM
           CLOSE F1
           MOVE WS-N TO WS-NE
           DISPLAY "COUNT" WS-NE
           STOP RUN.
