      *>--- conformance-case
      *> id: 2002-GR-13_3_5_3-1
      *> rules: [2002-GR-13.3.5.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.3.5.3 GR1 (Sort-merge file description entry). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDREC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT-FILE ASSIGN TO "SRTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SRT-FILE
           RECORD CONTAINS 6 CHARACTERS.
       01  SRT-REC.
           05 SRT-KEY PIC X(3).
           05 SRT-DAT PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M1.
           SORT SRT-FILE ON ASCENDING KEY SRT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       IN-PROC SECTION.
       I1.
           MOVE "CCC333" TO SRT-REC
           RELEASE SRT-REC
           MOVE "AAA111" TO SRT-REC
           RELEASE SRT-REC.
       OUT-PROC SECTION.
       O1.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SRT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SRT-REC
               END-RETURN
           END-PERFORM.
