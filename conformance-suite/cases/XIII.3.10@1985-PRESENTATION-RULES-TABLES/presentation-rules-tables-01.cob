      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIII_3_10_10-1
      *> rules: [1985-GR-XIII.3.10.10-1, 1985-GR-XIII.3.10.10-p1]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.10.10 GR1 (PRESENTATION RULES TABLES). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFLIM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO RFOUT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT 20 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 15
           FOOTING 16.
       01  TYPE PAGE FOOTING LINE 17.
           05  COLUMN 1 PIC X(4) VALUE "PF17".
       01  RFG TYPE REPORT FOOTING LINE PLUS 1.
           05  COLUMN 1 PIC X(2) VALUE "RF".
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "DET".
       PROCEDURE DIVISION.
       DECLARATIVES.
       RF-USE SECTION.
           USE BEFORE REPORTING RFG.
       RF-USE-P.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE RF " WS-LC-E.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT RFILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER TERMINATE " WS-LC-E.
           CLOSE RFILE.
           EXIT PROGRAM.
       END PROGRAM RFLIM.
      *>--- test
      *> id: pb5244_report_footing_above_page_footing_next_group
      *> rules: [1985-GR-XIII.3.10.10-1, 1985-GR-XIII.3.10.9-5]
      *> portable: unverified
      *>---
      *> kb/Work PB5244. §1985:XIII.3.10.10 GR1 a. bounds a report
      *> footing that follows a page footing by "one greater than the
      *> final LINE-COUNTER setting established by the page footing",
      *> which its NEXT GROUP PLUS 2 makes 17 + 2 = 19 (§1985:XIII.3.10.9
      *> GR5 b.). The report footing's absolute LINE 18 lies above the
      *> upper limit 20 and is refused at 85 (COBOL2199, line 30). From
      *> COBOL-2002 the limit is the line after the page footing's last
      *> line (§2002:13.16.55.3 GR7g), 18, and the program is legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5244B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PB5244BR.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 20 LINES HEADING 3 FIRST DETAIL 4
           LAST DETAIL 15 FOOTING 16.
       01  TYPE PAGE FOOTING LINE 17 NEXT GROUP PLUS 2.
           05  COLUMN 1 PIC X(4) VALUE "PF17".
       01  RFG TYPE REPORT FOOTING LINE 18.
           05  COLUMN 1 PIC X(2) VALUE "RF".
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(2) VALUE "DL".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: pb5244_report_footing_after_page_footing_next_group
      *> rules: [1985-GR-XIII.3.10.10-1, 1985-GR-XIII.3.10.9-5]
      *> accept: [85]
      *>---
      *> kb/Work PB5244. §1985:XIII.3.10.10 GR1 a.: after a page
      *> footing on the same page, "the first line number on which the
      *> report footing report group can be presented is one greater
      *> than the final LINE-COUNTER setting established by the page
      *> footing report group", and §1985:XIII.3.10.9 GR5 a. makes that
      *> setting the page footing's NEXT GROUP integer, 19 here. So the
      *> report footing's absolute LINE 20 is legal (the page limit is
      *> 20) and the program translates and runs; LINE 18, between the
      *> page footing's last line and its NEXT GROUP, is the refusal
      *> pb5244_report_footing_above_page_footing_next_group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5244A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PB5244AR.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 20 LINES HEADING 3 FIRST DETAIL 4
           LAST DETAIL 15 FOOTING 16.
       01  TYPE PAGE FOOTING LINE 17 NEXT GROUP 19.
           05  COLUMN 1 PIC X(4) VALUE "PF17".
       01  RFG TYPE REPORT FOOTING LINE 20.
           05  COLUMN 1 PIC X(2) VALUE "RF".
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(2) VALUE "DL".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM PB5244A.
      *>--- test
      *> id: pb1003-report-footing-past-page-limit-85
      *> rules: [1985-GR-XIII.3.10.10-2]
      *> portable: unverified
      *>---
      *> kb/Work PB1003. The page footing PFG prints on line 10 and has
      *>   no NEXT GROUP clause, so its final LINE-COUNTER setting is 10
      *>   (§1985:XIII.3.10.9 GR5c). §1985:XIII.3.10.10 GR3b (cite.py: OK):
      *>   "the sum of the final LINE-COUNTER setting established by the
      *>   page footing report group and the integer of the first LINE
      *>   NUMBER clause" places the report footing's line at 10 + 3 = 13,
      *>   past "the line number specified by integer-1 of the PAGE
      *>   clause", 12, the last line it may take (GR2). §1985:XIII.3.15.3
      *>   SR1: "Neither integer-1 nor integer-2 may be specified in such
      *>   a way as to cause any line of a report group to be presented
      *>   outside the vertical subdivision of the page": refused
      *>   (COBOL2199). The legal side, LINE PLUS 1 after a NEXT GROUP
      *>   PLUS 1, is pb1003_report_footing_after_page_footing_85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1003RF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO P1003RF.
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       REPORT SECTION.
       RD R1 PAGE LIMIT IS 12 LINES HEADING 2 FIRST DETAIL 4
           LAST DETAIL 8 FOOTING 9.
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DE".
       01 PFG TYPE PF LINE 10.
          02 COLUMN 1 PIC X(2) VALUE "PF".
       01 RFG TYPE RF LINE PLUS 3.
          02 COLUMN 1 PIC X(2) VALUE "RF".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PF1.
           STOP RUN.
      *>--- test
      *> id: pb1003_report_footing_after_page_footing_85
      *> rules: [1985-GR-XIII.3.10.10-2]
      *> accept: [85]
      *>---
      *> kb/Work PB1003. The legal side of
      *>   pb1003-report-footing-past-page-limit-85: the report footing
      *>   still reaches the page limit 12, and no further.
      *> DERIVATION. GENERATE D1 presents the detail; TERMINATE presents
      *>   the page footing on line 10 (its LINE 10), whose NEXT GROUP
      *>   PLUS 1 makes its final LINE-COUNTER setting 10 + 1 = 11
      *>   (§1985:XIII.3.10.9 GR5b): "BEFORE RF 11". The report footing's
      *>   first line is "the sum of the final LINE-COUNTER setting
      *>   established by the page footing report group and the integer
      *>   of the first LINE NUMBER clause" (§1985:XIII.3.10.10 GR3b),
      *>   11 + 1 = 12, which GR2 allows (the PAGE LIMIT integer), and
      *>   "The final LINE-COUNTER setting is the line number on which
      *>   the final print line of the report footing report group is
      *>   presented" (GR4a): "AFTER TERMINATE 12".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1003RP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO P1003RP.
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD R1 PAGE LIMIT IS 12 LINES HEADING 2 FIRST DETAIL 4
           LAST DETAIL 8 FOOTING 9.
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DE".
       01 PFG TYPE PF LINE 10 NEXT GROUP PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "PF".
       01 RFG TYPE RF LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "RF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       RF-USE SECTION.
           USE BEFORE REPORTING RFG.
       RF-USE-P.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE RF " WS-LC-E.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER TERMINATE " WS-LC-E.
           CLOSE PF1.
           EXIT PROGRAM.
       END PROGRAM PB1003RP.
      *>--- test
      *> id: g85_bf35_06
      *> rules: [1985-GR-XIII.3.10.10-3]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.10.10 GR3 - first print line position of the
      *> report footing: a) an absolute LINE: that line; b) relative:
      *> the page footing's final LINE-COUNTER + the integer when a
      *> page footing was presented on the page, else integer-5
      *> (FOOTING) + the integer; c) LINE n ON NEXT PAGE: line n of a
      *> page holding no other group; d) no PAGE clause: LINE-COUNTER +
      *> the integer; e) no LINE clause: not presented.
      *>
      *> Six reports, each with one file read back as <report> P<page>
      *> L<line> <text>. Paged ones: PAGE LIMIT 10 HEADING 1 FIRST
      *> DETAIL 3 LAST DETAIL 6 FOOTING 7; each detail is LINE PLUS 1
      *> and lands on FIRST DETAIL line 3 (§1985:XIII.3.10.8 GR4b.
      *>
      *> RA (rule a): RF LINE 8 -> line 8. RB (rule b, first sentence):
      *> PF LINE 8, final LINE-COUNTER 8 (§1985:XIII.3.10.9 GR5c; RF
      *> LINE PLUS 2 -> 8 + 2 = line 10. RC (rule b, "Otherwise"): no
      *> PF; RF LINE PLUS 3 -> FOOTING 7 + 3 = line 10 (not LINE-
      *> COUNTER 3 + 3). RN (rule c): PF LINE 8 on page 1, then RF LINE
      *> 2 ON NEXT PAGE on line 2 of page 2, with no page footing on
      *> that page (§1985:XIII.3.20.4 GR7a. RU (rule d): no PAGE
      *> clause; two details on lines 1 and 2; RF LINE PLUS 2 -> 2 + 2
      *> = line 4. RE (rule e): RF with no LINE clause and no printable
      *> item (§1985:XIII.3.15.3 SR8): its USE procedure runs ("RFE
      *> USE", during TERMINATE, §1985:XIII.3.20.4 GR9 a b) and the
      *> file holds only the detail.
      *>
      *> Fails if any footing line lands elsewhere: RB on 9 (FOOTING 7
      *> + 2, ignoring the page footing), RC on 6 (LINE-COUNTER + 3),
      *> RN on page 1, RU anywhere but 4, or RE presenting a line or
      *> skipping its USE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3506.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTA ASSIGN TO "g85bf3506a.txt".
           SELECT PRTB ASSIGN TO "g85bf3506b.txt".
           SELECT PRTC ASSIGN TO "g85bf3506c.txt".
           SELECT PRTN ASSIGN TO "g85bf3506n.txt".
           SELECT PRTU ASSIGN TO "g85bf3506u.txt".
           SELECT PRTE ASSIGN TO "g85bf3506e.txt".
           SELECT CHKA ASSIGN TO "g85bf3506a.txt".
           SELECT CHKB ASSIGN TO "g85bf3506b.txt".
           SELECT CHKC ASSIGN TO "g85bf3506c.txt".
           SELECT CHKN ASSIGN TO "g85bf3506n.txt".
           SELECT CHKU ASSIGN TO "g85bf3506u.txt".
           SELECT CHKE ASSIGN TO "g85bf3506e.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTA REPORT IS RA.
       FD  PRTB REPORT IS RB.
       FD  PRTC REPORT IS RC.
       FD  PRTN REPORT IS RN.
       FD  PRTU REPORT IS RU.
       FD  PRTE REPORT IS RE.
       FD  CHKA.
       01  CHKA-REC      PIC X.
       FD  CHKB.
       01  CHKB-REC      PIC X.
       FD  CHKC.
       01  CHKC-REC      PIC X.
       FD  CHKN.
       01  CHKN-REC      PIC X.
       FD  CHKU.
       01  CHKU-REC      PIC X.
       FD  CHKE.
       01  CHKE-REC      PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF          PIC X     VALUE "N".
       01  WS-B            PIC X.
       01  WS-I            PIC 99    VALUE 0.
       01  WS-E            PIC 99    VALUE 0.
       01  WS-P            PIC 9     VALUE 1.
       01  WS-L            PIC 99    VALUE 1.
       01  WS-TAG          PIC X     VALUE SPACE.
       01  WS-LINE         PIC X(20) VALUE SPACES.
       01  WS-TXT          PIC X(3)  VALUE "TXT".
       01  WS-P-E PIC X.
       01  WS-L-E PIC Z9.
       REPORT SECTION.
       RD  RA PAGE LIMIT 10 LINES HEADING 1
               FIRST DETAIL 3 LAST DETAIL 6 FOOTING 7.
       01  D-A TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DA".
       01  TYPE REPORT FOOTING LINE 8.
           02  COLUMN 1 PIC X(3) VALUE "RFA".
       RD  RB PAGE LIMIT 10 LINES HEADING 1
               FIRST DETAIL 3 LAST DETAIL 6 FOOTING 7.
       01  D-B TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DB".
       01  TYPE PAGE FOOTING LINE 8.
           02  COLUMN 1 PIC X(3) VALUE "PFB".
       01  TYPE REPORT FOOTING LINE PLUS 2.
           02  COLUMN 1 PIC X(3) VALUE "RFB".
       RD  RC PAGE LIMIT 10 LINES HEADING 1
               FIRST DETAIL 3 LAST DETAIL 6 FOOTING 7.
       01  D-C TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DC".
       01  TYPE REPORT FOOTING LINE PLUS 3.
           02  COLUMN 1 PIC X(3) VALUE "RFC".
       RD  RN PAGE LIMIT 10 LINES HEADING 1
               FIRST DETAIL 3 LAST DETAIL 6 FOOTING 7.
       01  D-N TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DN".
       01  TYPE PAGE FOOTING LINE 8.
           02  COLUMN 1 PIC X(3) VALUE "PFN".
       01  TYPE REPORT FOOTING LINE 2 ON NEXT PAGE.
           02  COLUMN 1 PIC X(3) VALUE "RFN".
       RD  RU.
       01  D-U TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DD".
       01  TYPE REPORT FOOTING LINE PLUS 2.
           02  COLUMN 1 PIC X(3) VALUE "RFD".
       RD  RE PAGE LIMIT 10 LINES HEADING 1
               FIRST DETAIL 3 LAST DETAIL 6 FOOTING 7.
       01  D-E TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DX".
       01  RF-E TYPE REPORT FOOTING.
           02  RF-E-V PIC X(3) SOURCE WS-TXT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-RFE SECTION.
           USE BEFORE REPORTING RF-E.
       U-RFE-P.
           DISPLAY "RFE USE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRTA PRTB PRTC PRTN PRTU PRTE.
           INITIATE RA RB RC RN RU RE.
           GENERATE D-A.
           GENERATE D-B.
           GENERATE D-C.
           GENERATE D-N.
           GENERATE D-U.
           GENERATE D-U.
           GENERATE D-E.
           TERMINATE RA RB RC RN RU RE.
           CLOSE PRTA PRTB PRTC PRTN PRTU PRTE.
           PERFORM READ-A.
           PERFORM READ-B.
           PERFORM READ-C.
           PERFORM READ-N.
           PERFORM READ-U.
           PERFORM READ-E.
           EXIT PROGRAM.
       READ-A.
           MOVE "A" TO WS-TAG.
           PERFORM RESET-RB.
           OPEN INPUT CHKA.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHKA
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHKA-REC TO WS-B
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHKA.
           PERFORM SHOW-LINE.
       READ-B.
           MOVE "B" TO WS-TAG.
           PERFORM RESET-RB.
           OPEN INPUT CHKB.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHKB
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHKB-REC TO WS-B
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHKB.
           PERFORM SHOW-LINE.
       READ-C.
           MOVE "C" TO WS-TAG.
           PERFORM RESET-RB.
           OPEN INPUT CHKC.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHKC
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHKC-REC TO WS-B
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHKC.
           PERFORM SHOW-LINE.
       READ-N.
           MOVE "N" TO WS-TAG.
           PERFORM RESET-RB.
           OPEN INPUT CHKN.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHKN
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHKN-REC TO WS-B
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHKN.
           PERFORM SHOW-LINE.
       READ-U.
           MOVE "U" TO WS-TAG.
           PERFORM RESET-RB.
           OPEN INPUT CHKU.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHKU
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHKU-REC TO WS-B
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHKU.
           PERFORM SHOW-LINE.
       READ-E.
           MOVE "E" TO WS-TAG.
           PERFORM RESET-RB.
           OPEN INPUT CHKE.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHKE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHKE-REC TO WS-B
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHKE.
           PERFORM SHOW-LINE.
       RESET-RB.
           MOVE "N" TO WS-EOF.
           MOVE 1 TO WS-P.
           MOVE 1 TO WS-L.
           MOVE 0 TO WS-I.
           MOVE 0 TO WS-E.
           MOVE SPACES TO WS-LINE.
       TAKE-BYTE.
           IF WS-B = SYM-LF
               PERFORM SHOW-LINE
               ADD 1 TO WS-L
           ELSE
               IF WS-B = SYM-FF
                   PERFORM SHOW-LINE
                   ADD 1 TO WS-P
                   MOVE 1 TO WS-L
               ELSE
                   IF WS-B NOT = SYM-CR
                       ADD 1 TO WS-I
                       MOVE WS-B TO WS-LINE (WS-I:1)
                       IF WS-B NOT = SPACE
                           MOVE WS-I TO WS-E
                       END-IF
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               MOVE WS-P TO WS-P-E
               MOVE WS-L TO WS-L-E
               DISPLAY WS-TAG " P" WS-P-E " L" WS-L-E " "
                   WS-LINE (1:WS-E)
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
           MOVE 0 TO WS-E.
       END PROGRAM G85BF3506.
      *>--- test
      *> id: g85_f29_03
      *> rules: [1985-GR-XIII.3.10.10-4]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.10.10 GR4 - final LINE-COUNTER setting rules of
      *> the report footing: "a. The final LINE-COUNTER setting is the
      *> line number on which the final print line of the report
      *> footing report group is presented." "b. LINE-COUNTER is
      *> unaffected by the processing of a nonprintable report group."
      *> Two unpaged reports (§1985:XIII.3.8.4 GR3). Table 5, row R,
      *> PAGE clause omitted: first print line 3d, final setting 4a;
      *> row blank (no LINE clause): 3e, 4b.
      *> R1 (rule 4a). GENERATE D1 (LINE PLUS 1): 0 + 1 = line 1
      *>   (§1985:XIII.3.10.8 GR4d), LC 1. TERMINATE presents RF1:
      *>   3d gives 1 + 2 = line 3; its second line is relative, so
      *>   3 + 1 = line 4 (§1985:XIII.3.15.4 GR4). 4a: LC = 4.
      *> R2 (rule 4b). Two GENERATE D2 put LC at 1 then 2. RF2 has
      *>   no LINE clause and no COLUMN clause, so it defines no
      *>   printable item: it is processed (its USE procedure runs,
      *>   §1985:XIII.3.20.4 GR9a) and not presented, and 4b leaves
      *>   LC at 2, both in its USE procedure and after TERMINATE.
      *> The read-back of R1's file shows the footing lines at 3, 4.
      *> Fails if the final setting is taken from the first footing
      *> line (3), stays at the detail's (1), or if the nonprintable
      *> footing moves R2's LINE-COUNTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2903.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT1 ASSIGN TO "g85f2903a.txt".
           SELECT PRT2 ASSIGN TO "g85f2903b.txt".
           SELECT CHK  ASSIGN TO "g85f2903a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT1 REPORT IS R1.
       FD  PRT2 REPORT IS R2.
       FD  CHK.
       01  CHK-REC         PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF          PIC X     VALUE "N".
       01  WS-I            PIC 99    VALUE 0.
       01  WS-LN           PIC 99    VALUE 0.
       01  WS-LC           PIC 99    VALUE 0.
       01  WS-TAG          PIC X(4)  VALUE "TAG2".
       01  WS-LINE         PIC X(20) VALUE SPACES.
       01  WS-LC-E PIC Z9.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "D1".
       01  RF1 TYPE RF.
           02  LINE PLUS 2.
               03  COLUMN 1 PIC X(4) VALUE "RF-A".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(4) VALUE "RF-B".
       RD  R2.
       01  D2 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "D2".
       01  RF2 TYPE RF.
           02  RF2-V PIC X(4) SOURCE WS-TAG.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-RF2 SECTION.
           USE BEFORE REPORTING RF2.
       D-RF2-P.
           MOVE LINE-COUNTER IN R2 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "RF2 USE LC " WS-LC-E.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT1 PRT2.
           INITIATE R1 R2.
           GENERATE D1.
           GENERATE D2.
           GENERATE D2.
           TERMINATE R1.
           MOVE LINE-COUNTER IN R1 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R1 LC " WS-LC-E.
           TERMINATE R2.
           MOVE LINE-COUNTER IN R2 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R2 LC " WS-LC-E.
           CLOSE PRT1 PRT2.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           EXIT PROGRAM.
       TAKE-BYTE.
           IF CHK-REC = SYM-LF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-CR AND CHK-REC NOT = SYM-FF
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               MOVE WS-LN TO WS-LN-E
               DISPLAY "LINE " WS-LN-E " [" WS-LINE(1:4) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM G85F2903.
      *>--- test
      *> id: 1985-GR-XIII_3_10_2-p11
      *> rules: [1985-GR-XIII.3.10.2-p11]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.10.2 p11 (PRESENTATION RULES TABLES). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-99 g5: 1985 XIII.3.10.2 p11 final LINE-COUNTER setting
      * rules for RH (XIII.3.10.6 GR5a: absolute NEXT GROUP) and PF
      * (XIII.3.10.9 GR5b: relative NEXT GROUP).
      * Expected: RH at L02, NEXT GROUP 5 -> LC 5, PH LINE PLUS 1
      * at L06; DE LINE 9 (LC 09); PF LINE 17 NEXT GROUP PLUS 2
      * -> LC 19, RF LINE PLUS 1 at L20.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G5RHPF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "G5RHPF.TXT".
           SELECT CHK ASSIGN TO "G5RHPF.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-PG   PIC 9     VALUE 1.
       01  WS-LC   PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-LC-E PIC Z9.
       01  WS-PG-E PIC X.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES HEADING 2 FIRST DETAIL 8
           LAST DETAIL 14 FOOTING 16.
       01  RH1 TYPE RH LINE 2 NEXT GROUP 5.
           03  COLUMN 1 PIC X(2) VALUE "RH".
       01  PH1 TYPE PH LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "PH".
       01  D1 TYPE DE LINE 9.
           03  COLUMN 1 PIC X(2) VALUE "D1".
       01  PF1 TYPE PF LINE 17 NEXT GROUP PLUS 2.
           03  COLUMN 1 PIC X(2) VALUE "PF".
       01  RF1 TYPE RF LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "RF".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC " WS-LC-E.
           TERMINATE R1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK-REC TO WS-BYTE
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           EXIT PROGRAM.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN WS-BYTE = SYM-X0A
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = SYM-X0C
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   MOVE 0 TO WS-LN
                   ADD 1 TO WS-PG
               WHEN WS-BYTE = SYM-X0D
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               MOVE WS-PG TO WS-PG-E
               MOVE WS-LN TO WS-LN-E
               DISPLAY "P" WS-PG-E " L" WS-LN-E " [" WS-LINE(1:4) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM G5RHPF.
      *>--- test
      *> id: 1985-GR-XIII_3_10_2-p2
      *> rules: [1985-GR-XIII.3.10.2-p2, 1985-GR-XIII.3.10.3-1, 1985-GR-XIII.3.10.3-2, 1985-GR-XIII.3.10.3-3, 1985-GR-XIII.3.10.3-p2]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.10.2 p2; §1985:XIII.3.10.3 GR1; §1985:XIII.3.10.3
      *> GR2; §1985:XIII.3.10.3 GR3; §1985:XIII.3.10.3 p2 (PRESENTATION
      *> RULES TABLES). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-17.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * XIII.3.10.3 (1)-(3), XIII.3.10.2-p2: LINE NUMBER sequences
      * 'A R' (RH), 'R' (DE) and 'NP R' (RF) are permissible.
      * Expected (page/line/text of each non-blank line):
      *   P1 L02 RH1 / P1 L03 RH2 (RH table rule 3a: absolute line)
      *   P1 L06 DE1 (first body group, relative: FIRST DETAIL 6)
      *   P2 L04 RF1 / P2 L05 RF2 (RF table rule 3c: NEXT PAGE, a
      *   page of its own, absolute line 4, then +1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "rwseq.txt".
           SELECT CHK ASSIGN TO "rwseq.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-PG   PIC 9     VALUE 1.
       01  WS-LINE PIC X(10) VALUE SPACES.
       01  WS-PG-E PIC X.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT 30 LINES HEADING 1 FIRST DETAIL 6
           LAST DETAIL 20 FOOTING 25.
       01  RH-1 TYPE RH.
           02  LINE 2.
               03  COLUMN 1 PIC X(3) VALUE "RH1".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(3) VALUE "RH2".
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "DE1".
       01  RF-1 TYPE RF.
           02  LINE 4 ON NEXT PAGE.
               03  COLUMN 1 PIC X(3) VALUE "RF1".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(3) VALUE "RF2".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DE-1.
           TERMINATE R-1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           EXIT PROGRAM.
       TAKE-BYTE.
           IF CHK-REC = SYM-LF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC = SYM-FF
                   PERFORM SHOW-LINE
                   ADD 1 TO WS-PG
                   MOVE 0 TO WS-LN
               ELSE
                   IF CHK-REC NOT = SYM-CR
                       ADD 1 TO WS-I
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               MOVE WS-PG TO WS-PG-E
               MOVE WS-LN TO WS-LN-E
               DISPLAY "P" WS-PG-E " L" WS-LN-E " " WS-LINE(1:3)
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM RWSEQ.
      *>--- test
      *> id: 1985-GR-XIII_3_10_2-p8
      *> rules: [1985-GR-XIII.3.10.2-p8]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.10.2 p8 (PRESENTATION RULES TABLES). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-17 refute: 1985 first print line position rules and final
      * LINE-COUNTER setting rules on a PAGED report (XIII.3.10.6-10).
      * Expected (1985 rules): P1 L04 RH, L05 PH, L07 D1A, L08 D1B,
      * L09 D2, L16 PF; P2 L03 PH, L07 D1A, L08 D1B, L09 D3, L16 PF;
      * P3 L03 PH, L09 D1A, L10 D1B, L16 PF, L18 RF.
      * LC after GENERATEs: 08 12 08 15 10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S17RF1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S17RF1.TXT".
           SELECT CHK ASSIGN TO "S17RF1.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-PG   PIC 9     VALUE 1.
       01  WS-LC   PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-LC-E PIC Z9.
       01  WS-PG-E PIC X.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES HEADING 3 FIRST DETAIL 7
           LAST DETAIL 14 FOOTING 15.
       01  RH1 TYPE RH LINE PLUS 2.
           03  COLUMN 1 PIC X(2) VALUE "RH".
       01  PH1 TYPE PH LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "PH".
       01  D1 TYPE DE.
           03  LINE PLUS 2.
               05  COLUMN 1 PIC X(3) VALUE "D1A".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(3) VALUE "D1B".
       01  D2 TYPE DE LINE PLUS 1 NEXT GROUP 12.
           03  COLUMN 1 PIC X(2) VALUE "D2".
       01  D3 TYPE DE LINE PLUS 1 NEXT GROUP 8.
           03  COLUMN 1 PIC X(2) VALUE "D3".
       01  PF1 TYPE PF LINE 16.
           03  COLUMN 1 PIC X(2) VALUE "PF".
       01  RF1 TYPE RF LINE PLUS 2.
           03  COLUMN 1 PIC X(2) VALUE "RF".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC " WS-LC-E.
           GENERATE D2.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC " WS-LC-E.
           GENERATE D1.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC " WS-LC-E.
           GENERATE D3.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC " WS-LC-E.
           GENERATE D1.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC " WS-LC-E.
           TERMINATE R1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK-REC TO WS-BYTE
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           EXIT PROGRAM.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN WS-BYTE = SYM-X0A
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = SYM-X0C
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   MOVE 0 TO WS-LN
                   ADD 1 TO WS-PG
               WHEN WS-BYTE = SYM-X0D
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               MOVE WS-PG TO WS-PG-E
               MOVE WS-LN TO WS-LN-E
               DISPLAY "P" WS-PG-E " L" WS-LN-E " [" WS-LINE(1:4) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM S17RF1.
      *>--- test
      *> id: 1985-GR-XIII_3_10_4-p1
      *> rules: [1985-GR-XIII.3.10.4-p1, 1985-GR-XIII.3.10.4-p2]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.10.4 p1; §1985:XIII.3.10.4 p2 (PRESENTATION RULES
      *> TABLES). An output test: the program must translate and run at
      *> 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/s-18.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985 XIII.3.10.4: 'A' alone where 'A R' is permitted, and
      * 'NP' alone where 'NP R' is permitted, take the same rules.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       01  WS-PC PIC 99.
       01  WS-PC-E PIC Z9.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 4
           LAST DETAIL 15
           FOOTING 18.
       01  TYPE IS REPORT HEADING
           LINE NUMBER IS 2.
           05  COLUMN 1 PIC X(5) VALUE "RH-A".
       01  DA TYPE IS DETAIL
           LINE NUMBER IS 5.
           05  COLUMN 1 PIC X(5) VALUE "DA-A".
       01  DAR TYPE IS DETAIL.
           05  LINE NUMBER IS 7.
               10  COLUMN 1 PIC X(5) VALUE "DAR-1".
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(5) VALUE "DAR-2".
       01  DNP TYPE IS DETAIL
           LINE NUMBER IS 6 ON NEXT PAGE.
           05  COLUMN 1 PIC X(5) VALUE "DNP".
       01  DNPR TYPE IS DETAIL.
           05  LINE NUMBER IS 9 ON NEXT PAGE.
               10  COLUMN 1 PIC X(6) VALUE "DNPR-1".
           05  LINE PLUS 2.
               10  COLUMN 1 PIC X(6) VALUE "DNPR-2".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           INITIATE RPT.
           GENERATE DA.
           PERFORM SHOW.
           GENERATE DAR.
           PERFORM SHOW.
           GENERATE DNP.
           PERFORM SHOW.
           GENERATE DNPR.
           PERFORM SHOW.
           TERMINATE RPT.
           CLOSE PRT-FILE.
           EXIT PROGRAM.
       SHOW.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "PAGE " WS-PC-E " LC " WS-LC-E.
       END PROGRAM P01.
      *>--- test
      *> id: 1985-GR-XIII_3_10_5-p1
      *> rules: [1985-GR-XIII.3.10.5-p1]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.10.5 p1 (PRESENTATION RULES TABLES). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-18.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 XIII.3.10.5: an absolute NEXT GROUP value that cannot
      * be accommodated on the current page is saved; after page
      * advance the next body group is positioned by it (line 7 of
      * page 2, not FIRST DETAIL line 3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       01  WS-PC PIC 99.
       01  WS-PC-E PIC Z9.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 15
           FOOTING 18.
       01  DL TYPE IS DETAIL
           LINE NUMBER IS PLUS 1
           NEXT GROUP IS 6.
           05  COLUMN 1 PIC X(5) VALUE "DL".
       01  DX TYPE IS DETAIL
           LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "DX".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           INITIATE RPT.
           GENERATE DL.
           PERFORM SHOW.
           GENERATE DL.
           PERFORM SHOW.
           GENERATE DX.
           PERFORM SHOW.
           TERMINATE RPT.
           CLOSE PRT-FILE.
           EXIT PROGRAM.
       SHOW.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "PAGE " WS-PC-E " LC " WS-LC-E.
       END PROGRAM P02.
