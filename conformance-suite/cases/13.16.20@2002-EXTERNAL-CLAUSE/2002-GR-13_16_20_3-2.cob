      *>--- conformance-case
      *> id: 2002-GR-13_16_20_3-2
      *> rules: [2002-GR-13.16.20.3-2, 2014-GR-13.18.22.3-2,
      *>    2014-GR-13.18.22.3-3, 2002-GR-13.16.20.3-3,
      *>    2002-SR-13.16.20.2-1, 2014-SR-13.18.22.2-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.20.3 GR2 (EXTERNAL clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTMAIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "EXTFILE.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL.
       01  EXT-REC PIC X(6).
       PROCEDURE DIVISION.
           OPEN OUTPUT EXT-FILE
           MOVE "SHARED" TO EXT-REC
           CALL "EXTSUB"
           DISPLAY EXT-REC
           WRITE EXT-REC
           CLOSE EXT-FILE
           STOP RUN.
       END PROGRAM EXTMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTSUB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "EXTFILE.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL.
       01  EXT-REC PIC X(6).
       PROCEDURE DIVISION.
           DISPLAY EXT-REC
           MOVE "ALTERD" TO EXT-REC
           EXIT PROGRAM.
       END PROGRAM EXTSUB.
