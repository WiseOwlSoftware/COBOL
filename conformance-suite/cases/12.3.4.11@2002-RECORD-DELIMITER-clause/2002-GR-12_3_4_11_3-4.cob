      *>--- conformance-case
      *> id: 2002-GR-12_3_4_11_3-4
      *> rules: [2002-GR-12.3.4.11.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.11.3 GR4 (RECORD DELIMITER clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: Which feature-names does the
      *> implementor allow in RECORD DELIMITER, and what
      *> length-determining method is associated with each, such that a
      *> written variable-length record is recovered on READ? Placed
      *> from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECDELIM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "DELIMF"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS STANDARD-1.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
               DEPENDING ON WS-LEN.
       01  F-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 99.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "ABC" TO F-REC
           MOVE 3 TO WS-LEN
           WRITE F-REC
           MOVE "HELLOWORLD" TO F-REC
           MOVE 10 TO WS-LEN
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           PERFORM UNTIL WS-EOF = "Y"
               READ F
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY WS-LEN " " F-REC(1:WS-LEN)
               END-READ
           END-PERFORM
           CLOSE F
           STOP RUN.
