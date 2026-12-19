      *>--- conformance-case
      *> id: 2002-GR-9_1_1-p2
      *> rules: [2002-GR-9.1.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.1 p2 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: Portability
      *> rules forbid DISPLAY of an unedited numeric item. WS-N (PIC 9)
      *> is DISPLAYed twice. The rule is shown by READ fetching one
      *> logical record per execution; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FILEREC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FILEREC.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 0.
       01  WS-NE PIC Z.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "AAA" TO F1-REC
           WRITE F1-REC
           MOVE "BBB" TO F1-REC
           WRITE F1-REC
           MOVE "CCC" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           PERFORM UNTIL WS-EOF = "Y"
              READ F1
                 AT END
                    MOVE "Y" TO WS-EOF
                 NOT AT END
                    ADD 1 TO WS-N
                    MOVE WS-N TO WS-NE
                    DISPLAY WS-NE " " F1-REC
              END-READ
           END-PERFORM
           CLOSE F1
           MOVE WS-N TO WS-NE
           DISPLAY "COUNT " WS-NE
           STOP RUN.
