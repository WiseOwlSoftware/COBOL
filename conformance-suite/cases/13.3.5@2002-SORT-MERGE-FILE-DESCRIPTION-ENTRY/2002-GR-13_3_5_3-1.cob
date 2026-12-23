      *>--- conformance-case
      *> id: 2002-GR-13_3_5_3-1
      *> rules: [2002-GR-13.3.5.3-1, 2014-GR-8.3.1.1.1.9-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.3.5.3 GR1 (Sort-merge file description entry). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDBYTE4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT-FILE ASSIGN TO "SRTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SRT-FILE
           RECORD CONTAINS 4 CHARACTERS.
       01  SRT-REC PIC N(2).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-LEN PIC 9.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M1.
           MOVE FUNCTION BYTE-LENGTH(SRT-REC) TO WS-LEN
           DISPLAY "BYTES " WS-LEN
           SORT SRT-FILE ON ASCENDING KEY SRT-REC
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       IN-PROC SECTION.
       I1.
           MOVE N"BB" TO SRT-REC
           RELEASE SRT-REC
           MOVE N"AA" TO SRT-REC
           RELEASE SRT-REC.
       OUT-PROC SECTION.
       O1.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SRT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY FUNCTION DISPLAY-OF(SRT-REC)
               END-RETURN
           END-PERFORM.
