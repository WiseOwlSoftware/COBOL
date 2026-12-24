      *>--- conformance-case
      *> id: 2002-GR-12_3_4_10_3-3
      *> rules: [2002-GR-12.3.4.10.3-2]
      *> accept: [2002]
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.10.3 GR2 (PADDING CHARACTER clause): "If the
      *> PADDING CHARACTER clause is not applicable to the device
      *> type to which the file is assigned, the creation or
      *> recognition of padding characters shall not occur." The
      *> implementation forms no blocks on any file (docs/conformance
      *> 2002-DOC-B.3-9), so the clause has no effect and the program
      *> reads back what it wrote. GR3 fixes the padding value when
      *> the file is opened; the value is never used.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADCHR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PAD-FILE ASSIGN TO "PADFILE"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS PAD-CHAR
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  PAD-FILE.
       01  PAD-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  PAD-CHAR PIC X VALUE "*".
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "#" TO PAD-CHAR
           OPEN OUTPUT PAD-FILE
           DISPLAY FS
           MOVE "@" TO PAD-CHAR
           MOVE "ABCDEFGHIJ" TO PAD-REC
           WRITE PAD-REC
           DISPLAY FS
           CLOSE PAD-FILE
           OPEN INPUT PAD-FILE
           MOVE SPACES TO PAD-REC
           READ PAD-FILE
           DISPLAY FS
           DISPLAY PAD-REC
           DISPLAY PAD-CHAR
           CLOSE PAD-FILE
           STOP RUN.
