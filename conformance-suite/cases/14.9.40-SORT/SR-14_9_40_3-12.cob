      *>--- conformance-case
      *> id: SR-14_9_40_3-12
      *> rules: [SR-14.9.40.3-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.40.3 SR12 (SORT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "RELF.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
           SELECT SRTF ASSIGN TO "SRTF.TMP".
           SELECT OUTF ASSIGN TO "OUTF.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RELF.
       01  REL-REC PIC X(5).
       SD  SRTF.
       01  SRT-REC.
           05 SRT-KEY PIC X(5).
       FD  OUTF.
       01  OUT-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RELF
           MOVE "PEACH" TO REL-REC
           WRITE REL-REC
           MOVE "APPLE" TO REL-REC
           WRITE REL-REC
           MOVE "MANGO" TO REL-REC
           WRITE REL-REC
           CLOSE RELF
           SORT SRTF ON ASCENDING KEY SRT-KEY
               USING RELF
               GIVING OUTF
           OPEN INPUT OUTF
           PERFORM UNTIL WS-EOF = "Y"
               READ OUTF
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY OUT-REC
               END-READ
           END-PERFORM
           CLOSE OUTF
           STOP RUN.
