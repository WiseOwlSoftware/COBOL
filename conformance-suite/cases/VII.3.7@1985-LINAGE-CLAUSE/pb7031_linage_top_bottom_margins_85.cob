      *>--- conformance-case
      *> id: pb7031_linage_top_bottom_margins_85
      *> rules: [1985-GR-VII.3.7.4-4, 1985-GR-VII.3.7.4-5,
      *>     1985-SR-VII.3.7.3-4, 1985-GR-VII.3.7.4-7,
      *>    1985-GR-VII.4.7.4-18]
      *> accept: [85]
      *> requires: [A.3-37, A.3-37-line]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.7.4 GR4, GR5 and §1985:VII.3.7.3 SR4 (THE LINAGE
      *> CLAUSE). GR4 gives the top margin the number of lines of
      *> integer-3 or data-name-3, GR5 the bottom margin the number of
      *> lines of integer-4 or data-name-4, and SR4 lets either be zero.
      *> GR1 makes the logical page the sum of body, top and bottom, and
      *> GR10 lays the pages contiguously. The medium is read back one
      *> character at a time and each physical line is counted by its
      *> line feed (the symbolic character at ordinal position 11).
      *> File A: body 2, top margin by data item (1), bottom margin by
      *> data item (2): the page is 5 lines. Page 1 is lines 1 to 5, the
      *> body is lines 2-3, and AFTER ADVANCING 1 LINE puts the first
      *> record on body line 2: A on line 3. The second record would
      *> pass the body (counter 3 > 2): page 2 starts on line 6, its top
      *> margin is line 6, body line 1 is line 7: B on line 7. The third
      *> goes to body line 2: C on line 8, and 8 line feeds in all.
      *> File B: body 2, top margin 0 and bottom margin 0 (SR4): a page
      *> is 2 lines, A on line 2, B on line 3 (page 2 body line 1), C
      *> on line 4, and 4 line feeds in all.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7031D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF ARE 11.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTA ASSIGN TO "pb7031d-a.prt".
           SELECT RDA ASSIGN TO "pb7031d-a.prt".
           SELECT PRTB ASSIGN TO "pb7031d-b.prt".
           SELECT RDB ASSIGN TO "pb7031d-b.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTA LINAGE IS 2 LINES LINES AT TOP LN-T
               LINES AT BOTTOM LN-M.
       01  A-REC PIC X(4).
       FD  PRTB LINAGE IS 2 LINES LINES AT TOP 0 LINES AT BOTTOM 0.
       01  B-REC PIC X(4).
       FD  RDA.
       01  RA-CHAR PIC X.
       FD  RDB.
       01  RB-CHAR PIC X.
       WORKING-STORAGE SECTION.
       01  LN-T PIC 9 VALUE 1.
       01  LN-M PIC 9 VALUE 2.
       01  EOF-SW PIC 9 VALUE 0.
       01  POSN PIC 9(4) VALUE 0.
       01  AT-A PIC 9(4) VALUE 0.
       01  AT-B PIC 9(4) VALUE 0.
       01  AT-C PIC 9(4) VALUE 0.
       01  POSN-E PIC ZZZ9.
       01  AT-A-E PIC ZZZ9.
       01  AT-B-E PIC ZZZ9.
       01  AT-C-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRTA.
           MOVE "AAAA" TO A-REC.
           WRITE A-REC AFTER ADVANCING 1 LINE.
           MOVE "BBBB" TO A-REC.
           WRITE A-REC AFTER ADVANCING 1 LINE.
           MOVE "CCCC" TO A-REC.
           WRITE A-REC AFTER ADVANCING 1 LINE.
           CLOSE PRTA.
           OPEN INPUT RDA.
           PERFORM UNTIL EOF-SW = 1
               READ RDA
                   AT END MOVE 1 TO EOF-SW
                   NOT AT END PERFORM SCAN-A
               END-READ
           END-PERFORM.
           CLOSE RDA.
           PERFORM SHOW-LINES.
           MOVE 0 TO EOF-SW POSN AT-A AT-B AT-C.
           OPEN OUTPUT PRTB.
           MOVE "AAAA" TO B-REC.
           WRITE B-REC AFTER ADVANCING 1 LINE.
           MOVE "BBBB" TO B-REC.
           WRITE B-REC AFTER ADVANCING 1 LINE.
           MOVE "CCCC" TO B-REC.
           WRITE B-REC AFTER ADVANCING 1 LINE.
           CLOSE PRTB.
           OPEN INPUT RDB.
           PERFORM UNTIL EOF-SW = 1
               READ RDB
                   AT END MOVE 1 TO EOF-SW
                   NOT AT END PERFORM SCAN-B
               END-READ
           END-PERFORM.
           CLOSE RDB.
           PERFORM SHOW-LINES.
           STOP RUN.
       SCAN-A.
           IF RA-CHAR = SYM-LF
               ADD 1 TO POSN
           END-IF.
           IF RA-CHAR = "A" AND AT-A = 0
               COMPUTE AT-A = POSN + 1
           END-IF.
           IF RA-CHAR = "B" AND AT-B = 0
               COMPUTE AT-B = POSN + 1
           END-IF.
           IF RA-CHAR = "C" AND AT-C = 0
               COMPUTE AT-C = POSN + 1
           END-IF.
       SCAN-B.
           IF RB-CHAR = SYM-LF
               ADD 1 TO POSN
           END-IF.
           IF RB-CHAR = "A" AND AT-A = 0
               COMPUTE AT-A = POSN + 1
           END-IF.
           IF RB-CHAR = "B" AND AT-B = 0
               COMPUTE AT-B = POSN + 1
           END-IF.
           IF RB-CHAR = "C" AND AT-C = 0
               COMPUTE AT-C = POSN + 1
           END-IF.
       SHOW-LINES.
           MOVE POSN TO POSN-E.
           MOVE AT-A TO AT-A-E.
           MOVE AT-B TO AT-B-E.
           MOVE AT-C TO AT-C-E.
           DISPLAY "LINES=" POSN-E " A@=" AT-A-E " B@=" AT-B-E
               " C@=" AT-C-E.
