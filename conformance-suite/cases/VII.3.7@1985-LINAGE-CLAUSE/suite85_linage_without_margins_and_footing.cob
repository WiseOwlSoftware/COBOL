      *>--- conformance-case
      *> id: suite85_linage_without_margins_and_footing
      *> rules: [1985-GR-VII.3.7.4-1, 1985-GR-VII.4.7.4-18]
      *> accept: [85]
      *> requires: [A.3-37, A.3-37-line]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.7.4 GR1: "If the LINES AT TOP or LINES AT BOTTOM
      *> phrases are not specified, the values of these items are zero.
      *> If the FOOTING phrase is not specified, no end-of-page
      *> condition independent of the page overflow condition exists."
      *> The page has three lines. A is on line 2 and D on line 3, the
      *> last one: neither overflows the page, so no condition exists. B
      *> does not fit and starts the next page on its first line, which
      *> is line 4 of the file, and C is on line 5. A compiler with a
      *> margin of one line writes B on line 5 or later, and one that
      *> takes the last line as the footing area reports the condition
      *> for D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85LNM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A ARE 11.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "s85lnm.prt".
           SELECT CHK ASSIGN TO "s85lnm.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  P LINAGE IS 3 LINES.
       01  P-REC PIC X.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-EOF  PIC X VALUE "N".
       01  W-LINE PIC 99 VALUE 1.
       01  W-E    PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT P.
           MOVE "A" TO P-REC.
           WRITE P-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "PAGE END A".
           MOVE "D" TO P-REC.
           WRITE P-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "PAGE END D".
           MOVE "B" TO P-REC.
           WRITE P-REC AFTER ADVANCING 2 LINES
               AT END-OF-PAGE DISPLAY "PAGE END B".
           MOVE "C" TO P-REC.
           WRITE P-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "PAGE END C".
           CLOSE P.
           OPEN INPUT CHK.
           PERFORM TAKE-BYTE UNTIL W-EOF = "Y".
           CLOSE CHK.
           STOP RUN.
       TAKE-BYTE.
           MOVE SPACE TO CHK-REC.
           READ CHK AT END MOVE "Y" TO W-EOF.
           IF W-EOF = "N" AND CHK-REC = SYM-X0A
               ADD 1 TO W-LINE.
           IF W-EOF = "N" AND
                   (CHK-REC = "A" OR "B" OR "C" OR "D")
               MOVE W-LINE TO W-E
               DISPLAY CHK-REC W-E.
