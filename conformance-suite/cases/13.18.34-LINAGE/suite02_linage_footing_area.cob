      *>--- conformance-case
      *> id: suite02_linage_footing_area
      *> rules: [2002-GR-13.16.32.3-3, 2014-GR-13.18.34.3-3,
      *>    GR-13.18.34.4-3, 2002-GR-14.8.47.3-22,
      *>    2014-GR-14.9.47.3-23, GR-14.9.51.4-26]
      *> accept: {from: 2002}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.32.3 GR3, §2014:13.18.34.3 GR3 and §2023:13.18.34.4
      *> GR3: "The footing area is the area of the page body between the
      *> footing start and the page size, inclusive." The page body has
      *> five lines and the footing area starts on line 3. The four
      *> WRITE statements print on lines 2, 3, 4 and 5. Line 2 is above
      *> the footing area: no end-of-page condition. Lines 3, 4 and 5
      *> are in it: the END-OF-PAGE phrase is executed. Whether the
      *> WRITE on line 5, the page size, is a page overflow as well does
      *> not matter: that is an end-of-page condition too, and
      *> LINAGE-COUNTER is not displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02FTGA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s02ftga.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  F LINAGE IS 5 LINES WITH FOOTING AT 3.
       01  F-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "AAAA" TO F-REC.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "LINE 2 EOP"
               NOT AT END-OF-PAGE DISPLAY "LINE 2 NO EOP"
           END-WRITE.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "LINE 3 EOP"
               NOT AT END-OF-PAGE DISPLAY "LINE 3 NO EOP"
           END-WRITE.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "LINE 4 EOP"
               NOT AT END-OF-PAGE DISPLAY "LINE 4 NO EOP"
           END-WRITE.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "LINE 5 EOP"
               NOT AT END-OF-PAGE DISPLAY "LINE 5 NO EOP"
           END-WRITE.
           CLOSE F.
           STOP RUN.
