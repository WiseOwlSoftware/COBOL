      *>--- conformance-case
      *> id: pb6854-seq-linage-footing-operands-85
      *> rules: [1985-SR-VII.4.7.3-2, 1985-GR-VII.4.7.4-18]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB6854 (PB6752's witness gap 2) - a contained program WRITEs
      *> the global-name record of a SEQUENTIAL file whose FD has no GLOBAL
      *> clause and whose LINAGE clause names data items, all four of them the
      *> container's ordinary items (not global): LINAGE IS LN LINES, WITH
      *> FOOTING AT FT, LINES AT TOP TP, LINES AT BOTTOM BT. §1985:VII.4.7.3
      *> SR2 asks only that record-name-1 be a logical record of the file;
      *> §1985:X.4.6.4 GR2 lets the contained program reference it, and the
      *> WRITE reads the LINAGE operands without the contained program naming
      *> any of them.
      *> Expected, by the rules, with LN = 4, FT = 3, TP = 1, BT = 1 at OPEN
      *> OUTPUT (§1985:VII.3.7.4 GR6 and GR7a: the values at the OPEN
      *> determine the first page): LINAGE-COUNTER is set to one by the OPEN
      *> (GR9d) and incremented by one by a WRITE with no ADVANCING phrase
      *> (GR9c3). The footing area begins at line 3 (GR3: "specifies the line
      *> number within the page body at which the footing area begins") and
      *> §1985:VII.4.7.4 GR18: an end-of-page condition "occurs when the
      *> execution of such a WRITE statement causes the LINAGE-COUNTER to
      *> equal or exceed the value specified by integer-2 or the data item
      *> referenced by data-name-2". WRITE 1 -> counter 2 (no end-of-page),
      *> WRITE 2 -> 3 (end-of-page), WRITE 3 -> 4 (end-of-page). Each WRITE
      *> is successful (the file has no FILE STATUS clause, so the LINAGE operands
      *> are the only items of its clauses the WRITE needs a place for).
      *> A compiler that gives the contained program no place for
      *> LN, FT, TP or BT crashes; one that ignores FT never reports EOP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6854L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LF ASSIGN TO "pb6854l.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  LF
           LINAGE IS LN LINES WITH FOOTING AT FT
           LINES AT TOP TP LINES AT BOTTOM BT.
       01  PREC IS GLOBAL PIC X(8).
       WORKING-STORAGE SECTION.
       01  LN PIC 99 VALUE 4.
       01  FT PIC 99 VALUE 3.
       01  TP PIC 99 VALUE 1.
       01  BT PIC 99 VALUE 1.
       01  STAGE PIC X(8) IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LF.
           MOVE "LINE-ONE" TO STAGE.
           CALL "PB6854LW".
           MOVE "LINE-TWO" TO STAGE.
           CALL "PB6854LW".
           MOVE "LINE-THR" TO STAGE.
           CALL "PB6854LW".
           CLOSE LF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6854LW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       WR-PARA.
           MOVE STAGE TO PREC.
           WRITE PREC
               AT END-OF-PAGE DISPLAY STAGE " EOP"
               NOT AT END-OF-PAGE DISPLAY STAGE " NOT-EOP"
           END-WRITE.
           EXIT PROGRAM.
       END PROGRAM PB6854LW.
       END PROGRAM PB6854L.
