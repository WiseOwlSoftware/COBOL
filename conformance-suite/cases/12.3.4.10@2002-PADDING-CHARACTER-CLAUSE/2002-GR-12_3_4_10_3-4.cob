      *>--- conformance-case
      *> id: 2002-GR-12_3_4_10_3-4
      *> rules: [2002-GR-12.3.4.10.3-2]
      *> accept: [2002]
      *> requires: [A.3-27, padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.10.3 GR2 (PADDING CHARACTER clause): "If the
      *> PADDING CHARACTER clause is not applicable to the device
      *> type to which the file is assigned, the creation or
      *> recognition of padding characters shall not occur." The
      *> implementation forms no blocks on any file (docs/conformance
      *> 2002-DOC-B.3-9), so the clause has no effect and the program
      *> reads back what it wrote. GR4 converts the padding value
      *> under CODE-SET; the value is never used.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADCS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPH-1 IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PAD-FILE ASSIGN TO "PADFILE"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS "*"
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  PAD-FILE
           CODE-SET IS ALPH-1.
       01  PAD-REC                PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT                PIC XX.
       01  WS-EOF                 PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PAD-FILE
           MOVE "REC1 ALPHA" TO PAD-REC
           WRITE PAD-REC
           MOVE "REC2 BETA" TO PAD-REC
           WRITE PAD-REC
           CLOSE PAD-FILE
           OPEN INPUT PAD-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ PAD-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY PAD-REC
               END-READ
           END-PERFORM
           CLOSE PAD-FILE
           DISPLAY "EOF"
           STOP RUN.
