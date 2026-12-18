      *>--- conformance-case
      *> id: 2002-GR-9_1_12_5-2
      *> rules: [2002-GR-9.1.12.5-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.5 GR2 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Which contents of the ASSIGN USING data item does the 2002 text
      *> make inconsistent with the ASSIGN specification? Is that left
      *> to the implementor, so that no portable program can force or
      *> exclude status 31? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOS31P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DATA-FILE ASSIGN USING WS-NAME
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  DATA-FILE.
       01  DATA-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(8) VALUE "IOS31F".
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT DATA-FILE
           IF WS-STAT = "31"
               DISPLAY "OPEN OUTPUT STATUS 31"
           ELSE
               IF WS-STAT = "00"
                   DISPLAY "OPEN OUTPUT OK"
               ELSE
                   DISPLAY "OPEN OUTPUT OTHER"
               END-IF
           END-IF
           MOVE "HELLO-IO" TO DATA-REC
           WRITE DATA-REC
           CLOSE DATA-FILE
           OPEN INPUT DATA-FILE
           IF WS-STAT = "00"
               DISPLAY "OPEN INPUT OK"
           ELSE
               DISPLAY "OPEN INPUT FAILED"
           END-IF
           READ DATA-FILE
           DISPLAY DATA-REC
           CLOSE DATA-FILE
           STOP RUN.
