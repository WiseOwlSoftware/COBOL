      *>--- conformance-case
      *> id: suite14_linage_end_of_page
      *> rules: [GR-13.18.34.4-2, GR-13.18.34.4-3, GR-14.9.51.4-26,
      *>    GR-14.9.51.4-28, 2014-GR-13.18.34.3-1, 2014-GR-13.18.34.3-2,
      *>    2014-GR-13.18.34.3-3, 2014-GR-13.18.34.3-7,
      *>    2014-SR-14.9.47.2-19, 2014-GR-14.9.47.3-23, 2014-DOC-A.3-31,
      *>    2002-GR-13.16.32.3-2, GR-13.18.34.4-6, 2002-GR-13.16.32.3-6,
      *>    2014-GR-13.18.34.3-6, 2002-GR-13.16.32.3-3, GR-13.18.34.4-7,
      *>    2002-GR-13.16.32.3-7, FMT-14.9.51.2, 2002-GR-13.16.32.3-1,
      *>    GR-13.18.34.4-1, 2002-GR-14.8.47.3-22]
      *> accept: {from: 2002}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> End-of-page and page overflow of a LINAGE file (§2023:14.9.51.4
      *> GR26 and GR28, §2014:14.9.47.3 GR23).
      *> The page body has five lines and FTG and PLN have a footing area
      *> from line 3. What a WRITE that stops on line 5, the page size,
      *> does is left open, because GR26 a) and b) do not agree there.
      *> Lines 3 and 4 are in the footing area: end-of-page. Line 2 is
      *> above it. Two lines after line 4 is past the page: overflow,
      *> end-of-page, and LINAGE-COUNTER is reset to 1.
      *> NFT has no footing area, so only the overflow is an end-of-page
      *> condition (§2023:13.18.34.4 GR1). Its last WRITE stops on line 5
      *> from line 1. By GR26 a) read by its words that is a page
      *> overflow, which resets LINAGE-COUNTER to 1; by the rule that a
      *> page overflow needs lines that "do not fit" it is none, and no
      *> end-of-page. In both readings an end-of-page with
      *> LINAGE-COUNTER still at 5, "independent of the page overflow
      *> condition", must not occur: a compiler that takes the page size
      *> as the footing start displays N5 FOOTING.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LEOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FTG ASSIGN TO "s14leopf.prt".
           SELECT NFT ASSIGN TO "s14leopn.prt".
           SELECT PLN ASSIGN TO "s14leopp.prt".
       DATA DIVISION.
       FILE SECTION.
       FD FTG LINAGE IS 5 LINES WITH FOOTING AT 3.
       01 F-REC PIC X(4).
       FD NFT LINAGE IS 5 LINES.
       01 N-REC PIC X(4).
       FD PLN LINAGE IS 5 LINES WITH FOOTING AT 3.
       01 P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 LF PIC 9(3).
       01 LN PIC 9(3).
       01 LP PIC 9(3).
       01 W-EOP PIC X VALUE "N".
       01  LF-E PIC ZZ9.
       01  LN-E PIC ZZ9.
       01  LP-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FTG.
           OPEN OUTPUT NFT.
           OPEN OUTPUT PLN.
           MOVE LINAGE-COUNTER OF FTG TO LF.
           MOVE LINAGE-COUNTER OF NFT TO LN.
           MOVE LF TO LF-E
           MOVE LN TO LN-E
           DISPLAY "OPEN F=" LF-E " N=" LN-E.
           MOVE "AAAA" TO F-REC.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "F1 EOP"
               NOT AT END-OF-PAGE DISPLAY "F1 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF FTG TO LF.
           MOVE LF TO LF-E
           DISPLAY "F1 LC=" LF-E.
           MOVE "BBBB" TO F-REC.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "F2 EOP"
               NOT AT END-OF-PAGE DISPLAY "F2 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF FTG TO LF.
           MOVE LF TO LF-E
           DISPLAY "F2 LC=" LF-E.
           MOVE "CCCC" TO F-REC.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "F3 EOP"
               NOT AT END-OF-PAGE DISPLAY "F3 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF FTG TO LF.
           MOVE LF TO LF-E
           DISPLAY "F3 LC=" LF-E.
           MOVE "DDDD" TO F-REC.
           WRITE F-REC AFTER ADVANCING 2 LINES
               AT END-OF-PAGE DISPLAY "F4 EOP"
               NOT AT END-OF-PAGE DISPLAY "F4 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF FTG TO LF.
           MOVE LF TO LF-E
           DISPLAY "F4 LC=" LF-E.
           MOVE "EEEE" TO N-REC.
           WRITE N-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "N1 EOP"
               NOT AT END-OF-PAGE DISPLAY "N1 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF NFT TO LN.
           MOVE LN TO LN-E
           DISPLAY "N1 LC=" LN-E.
           MOVE "FFFF" TO N-REC.
           WRITE N-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "N2 EOP"
               NOT AT END-OF-PAGE DISPLAY "N2 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF NFT TO LN.
           MOVE LN TO LN-E
           DISPLAY "N2 LC=" LN-E.
           MOVE "GGGG" TO N-REC.
           WRITE N-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "N3 EOP"
               NOT AT END-OF-PAGE DISPLAY "N3 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF NFT TO LN.
           MOVE LN TO LN-E
           DISPLAY "N3 LC=" LN-E.
           MOVE "HHHH" TO N-REC.
           WRITE N-REC AFTER ADVANCING 2 LINES
               AT END-OF-PAGE DISPLAY "N4 EOP"
               NOT AT END-OF-PAGE DISPLAY "N4 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF NFT TO LN.
           MOVE LN TO LN-E
           DISPLAY "N4 LC=" LN-E.
           MOVE "MMMM" TO N-REC.
           WRITE N-REC AFTER ADVANCING 4 LINES
               AT END-OF-PAGE MOVE "Y" TO W-EOP
           END-WRITE.
           IF W-EOP = "Y" AND LINAGE-COUNTER OF NFT = 5
               DISPLAY "N5 FOOTING"
           ELSE
               DISPLAY "N5 NO FOOTING"
           END-IF.
           MOVE "IIII" TO P-REC.
           WRITE P-REC
               AT END-OF-PAGE DISPLAY "P1 EOP"
               NOT AT END-OF-PAGE DISPLAY "P1 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF PLN TO LP.
           MOVE LP TO LP-E
           DISPLAY "P1 LC=" LP-E.
           MOVE "JJJJ" TO P-REC.
           WRITE P-REC
               AT END-OF-PAGE DISPLAY "P2 EOP"
               NOT AT END-OF-PAGE DISPLAY "P2 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF PLN TO LP.
           MOVE LP TO LP-E
           DISPLAY "P2 LC=" LP-E.
           MOVE "KKKK" TO P-REC.
           WRITE P-REC
               AT END-OF-PAGE DISPLAY "P3 EOP"
               NOT AT END-OF-PAGE DISPLAY "P3 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF PLN TO LP.
           MOVE LP TO LP-E
           DISPLAY "P3 LC=" LP-E.
           MOVE "LLLL" TO P-REC.
           WRITE P-REC AFTER ADVANCING 2 LINES
               AT END-OF-PAGE DISPLAY "P4 EOP"
               NOT AT END-OF-PAGE DISPLAY "P4 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF PLN TO LP.
           MOVE LP TO LP-E
           DISPLAY "P4 LC=" LP-E.
           CLOSE FTG.
           CLOSE NFT.
           CLOSE PLN.
           STOP RUN.
