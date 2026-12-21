      *>--- conformance-case
      *> id: GR-12_4_6_4_4-5
      *> rules: [GR-12.4.6.4.4-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.6.4.4 GR5 (SAME clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMESRT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SRTWORK".
           SELECT WORK-FILE ASSIGN TO "WORKF.DAT"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           SAME SORT AREA FOR SORT-FILE WORK-FILE.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC PIC X(5).
       FD  WORK-FILE.
       01  WORK-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT WORK-FILE
           MOVE "KEEP1" TO WORK-REC
           WRITE WORK-REC
           CLOSE WORK-FILE
           SORT SORT-FILE ON ASCENDING KEY SORT-REC
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           OPEN INPUT WORK-FILE
           READ WORK-FILE
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY WORK-REC
           END-READ
           CLOSE WORK-FILE
           STOP RUN.
       IN-PROC.
           MOVE "CCCCC" TO SORT-REC
           RELEASE SORT-REC
           MOVE "AAAAA" TO SORT-REC
           RELEASE SORT-REC
           MOVE "BBBBB" TO SORT-REC
           RELEASE SORT-REC.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SORT-REC
               END-RETURN
           END-PERFORM.
