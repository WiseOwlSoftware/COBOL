      *>--- conformance-case
      *> id: SR-14_9_51_3-21
      *> rules: [SR-14.9.51.3-21]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.51.3 SR21 (WRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPRG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUTFILE ASSIGN TO "TSTGLOB.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUTFILE IS GLOBAL.
       01  OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUTFILE
           CALL "INNERPRG"
           CLOSE OUTFILE
           OPEN INPUT OUTFILE
           PERFORM UNTIL WS-EOF = "Y"
               READ OUTFILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY "READ " OUT-REC
               END-READ
           END-PERFORM
           CLOSE OUTFILE
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPRG.
       PROCEDURE DIVISION.
       INNER-PARA.
           MOVE "ALPHA" TO OUT-REC
           WRITE OUT-REC
           MOVE "BETA" TO OUT-REC
           WRITE OUT-REC
           EXIT PROGRAM.
       END PROGRAM INNERPRG.
       END PROGRAM OUTERPRG.
