      *>--- conformance-case
      *> id: 2014-GR-12_4_4_3-3
      *> rules: [2014-GR-12.4.4.3-3, 2014-FMT-14.9.36.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.3 GR3 (File control entry). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G33SC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT ASSIGN USING WS-N.
           SELECT INF ASSIGN TO "g33cin.dat".
           SELECT INF2 ASSIGN TO "g33cin2.dat".
           SELECT OUTF ASSIGN USING WS-O.
           SELECT OPTIONAL CHK ASSIGN USING WS-O
               FILE STATUS IS CS.
       DATA DIVISION.
       FILE SECTION.
       SD SRT.
       01 SRT-REC PIC X(3).
       FD INF.
       01 INF-REC PIC X(3).
       FD INF2.
       01 INF2-REC PIC X(3).
       FD OUTF.
       01 OUT-REC PIC X(3).
       FD CHK.
       01 CHK-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-N PIC X(16).
       01 WS-O PIC X(16).
       01 CS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT INF
           MOVE "BBB" TO INF-REC
           WRITE INF-REC
           CLOSE INF
           OPEN OUTPUT INF2
           MOVE "CCC" TO INF2-REC
           WRITE INF2-REC
           CLOSE INF2
           MOVE SPACES TO WS-N
           MOVE "g33c1.dat" TO WS-O
           PERFORM SORT-IT
           MOVE "g33c2.dat" TO WS-O
           PERFORM MERGE-IT
           MOVE "g33c.srt" TO WS-N
           MOVE "g33c3.dat" TO WS-O
           PERFORM SORT-IT
           MOVE "g33c4.dat" TO WS-O
           PERFORM MERGE-IT
           STOP RUN.
       SORT-IT.
           SORT SRT ON ASCENDING KEY SRT-REC USING INF GIVING OUTF
           OPEN INPUT CHK
           DISPLAY "SORT " CS
           CLOSE CHK.
       MERGE-IT.
           MERGE SRT ON ASCENDING KEY SRT-REC USING INF INF2
               GIVING OUTF
           OPEN INPUT CHK
           DISPLAY "MERGE " CS
           CLOSE CHK.
