      *>--- conformance-case
      *> id: 2002-GR-9_1_3-p3
      *> rules: [2002-GR-9.1.3-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.3 p3 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXTFILE ASSIGN TO "EXTFDAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EXTFILE IS EXTERNAL.
       01  OUT-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT EXTFILE
           MOVE "REC-1" TO OUT-REC
           WRITE OUT-REC
           CALL "INNERP"
           CLOSE EXTFILE
           OPEN INPUT EXTFILE
           PERFORM UNTIL EOF-FLAG = "Y"
               READ EXTFILE
                   AT END
                       MOVE "Y" TO EOF-FLAG
                   NOT AT END
                       DISPLAY OUT-REC
               END-READ
           END-PERFORM
           CLOSE EXTFILE
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXTFILE ASSIGN TO "EXTFDAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EXTFILE IS EXTERNAL.
       01  IN-REC PIC X(5).
       PROCEDURE DIVISION.
           MOVE "REC-2" TO IN-REC
           WRITE IN-REC
           GOBACK.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
