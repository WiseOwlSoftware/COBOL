      *>--- conformance-case
      *> id: FMT-13_4_2
      *> rules: [FMT-13.4.2, 2014-FMT-13.2.1, 2014-FMT-13.4.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.4.2 (File section). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSEC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "FSECOUT".
           SELECT SRT-FILE ASSIGN TO "FSECSRT".
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       01  K-COUNT CONSTANT AS 3.
       SD  SRT-FILE.
       01  SRT-REC.
           05 SRT-KEY  PIC 9.
           05 SRT-NAME PIC X(5).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       01  SRT-KEY-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SRT-FILE ON ASCENDING KEY SRT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           DISPLAY "COUNT " K-COUNT
           STOP RUN.
       IN-PROC.
           MOVE 3 TO SRT-KEY
           MOVE "GAMMA" TO SRT-NAME
           RELEASE SRT-REC
           MOVE 1 TO SRT-KEY
           MOVE "ALPHA" TO SRT-NAME
           RELEASE SRT-REC
           MOVE 2 TO SRT-KEY
           MOVE "BETA " TO SRT-NAME
           RELEASE SRT-REC.
       OUT-PROC.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SRT-FILE
                   AT END
                       MOVE "Y" TO EOF-FLAG
                   NOT AT END
                       MOVE SRT-KEY TO SRT-KEY-E
                       DISPLAY SRT-KEY-E " " SRT-NAME
               END-RETURN
           END-PERFORM.
