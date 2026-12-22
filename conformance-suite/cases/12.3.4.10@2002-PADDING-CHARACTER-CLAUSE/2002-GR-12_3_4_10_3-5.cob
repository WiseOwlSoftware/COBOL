      *>--- conformance-case
      *> id: 2002-GR-12_3_4_10_3-5
      *> rules: [2002-GR-12.3.4.10.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.10.3 GR2 (PADDING CHARACTER clause): "If the
      *> PADDING CHARACTER clause is not applicable to the device
      *> type to which the file is assigned, the creation or
      *> recognition of padding characters shall not occur." The
      *> implementation forms no blocks on any file (docs/conformance
      *> 2002-DOC-B.3-9), so the clause has no effect and the program
      *> reads back what it wrote. GR5 supplies a padding value when
      *> the clause is absent; the value is never used.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADDEF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "PADTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-EOF  PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           MOVE "ALPHA     " TO SEQ-REC
           WRITE SEQ-REC
           MOVE "BETA-12345" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ SEQ-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY "REC=" SEQ-REC "|"
               END-READ
           END-PERFORM
           CLOSE SEQ-FILE
           DISPLAY "DONE"
           STOP RUN.
