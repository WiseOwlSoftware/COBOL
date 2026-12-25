*>--- conformance-case
*> id: pb1130_report_sum_size_line_overlap
*> rules: [GR-13.18.35.4-3, GR-13.18.54.4-2, GR-13.18.54.4-4, GR-14.9.16.4-8, GR-14.9.21.4-1,
*>    GR-14.9.46.4-5, 2002-GR-13.16.33.3-3, 2002-GR-14.8.15.3-8, 2002-GR-14.8.42.3-5,
*>    2002-GR-13.16.52.3-2, 2002-GR-14.8.20.3-1, 2014-GR-13.18.35.3-3,
*>    2014-DOC-A.4.10-25, 2014-GR-14.9.15.3-8, GR-14.6.13.1.6-T13.122]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.11]
*> source-format: free
*>---
       >>TURN EC-REPORT-LINE-OVERLAP CHECKING ON
      *> kb/Work PB1130 - a SUM counter's size error, and a nonfatal
      *> report exception that GENERATE and TERMINATE raise and resume
      *> after.
      *> "If this rule is violated the EC-REPORT-LINE-OVERLAP exception
      *> condition is set to exist and the results are undefined."
      *>   (§2002:13.16.33.3 GR3)
      *> "execution resumes at the next report item, line, or report
      *> group, whichever follows in logical order"
      *>   (§2002:14.8.15.3 GR8 for GENERATE, §2002:14.8.42.3 GR5 for
      *>   TERMINATE)
      *> DERIVATION. DET-O's LINE 5 and LINE 3 are legal (each has its
      *> own PRESENT WHEN), and with WS-K = 2 both are present, so the
      *> group violates GR3 at run time. LINE 5 is printed (the first
      *> body group on the page, absolute). LINE 3 is above the line
      *> already printed: EC-REPORT-LINE-OVERLAP is raised (its checking
      *> is ON), the declarative runs ("OVERLAP" + the EXCEPTION-STATUS
      *> name), and GENERATE resumes at the next line - there is none in
      *> DET-O, so LINE-COUNTER still names line 5, the last line
      *> printed (LC-O= 5). DET-P (LINE PLUS 1) prints on line 6
      *> (LC-P= 6). TERMINATE prints the final control footing CFO: its
      *> LINE 9 fits, its LINE 8 overlaps, the exception is raised again,
      *> and TERMINATE resumes and completes (AFTER-TERM). The report
      *> file is not read back: its record structure is the
      *> implementor's (§2002:13.3.4.3 GR4); LINE-COUNTER may be read
      *> "in any context where an integer data item may appear"
      *> (§2002:8.4.2.14.2 SR1).
      *> R-S - THE SUM COUNTER (checking OFF for EC-REPORT-SUM-SIZE). The
      *> counter S-CTR has the two digits of PIC 99 (§2002:13.16.52.3
      *> GR1), and each addition is made as an ADD with ON SIZE ERROR
      *> (GR3). The first GENERATE adds 60; the second adds 60 again, and
      *> 120 does not fit: a size error, so the counter keeps 60 and its
      *> indicator is set. A USE BEFORE REPORTING procedure of the final
      *> footing shows the counter (a sum counter "may be inspected" in
      *> the procedure division, §2002:13.7.5.1.3 SR1): S-CTR=60 (the
      *> defect showed the high-order-truncated 20). The report is
      *> INITIATEd again, which zeroes the counter and unsets the
      *> indicator (§2002:14.8.20.3 GR1a, 13.16.52.3 GR2), and one
      *> GENERATE of 5 shows S-CTR= 5. (That the printable item of a
      *> counter whose indicator is set is printed as spaces, GR4, is in
      *> the report file, which is not read back.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1130SO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRS ASSIGN TO "pb1130s.txt".
           SELECT PRO ASSIGN TO "pb1130o.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRS REPORT IS R-S.
       FD  PRO REPORT IS R-O.
       WORKING-STORAGE SECTION.
       01  WS-K    PIC 9     VALUE 1.
       01  WS-N    PIC 99    VALUE 60.
       01  LC      PIC Z9.
       REPORT SECTION.
       RD  R-S CONTROL IS FINAL.
       01  DET-S TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-N.
       01  CF-S TYPE CF FINAL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "S=".
           02  S-CTR COLUMN 3 PIC 99 SUM WS-N.
       RD  R-O CONTROL IS FINAL
           PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 18.
       01  DET-O TYPE DE.
           02  LINE 5 PRESENT WHEN WS-K > 0.
               03  COLUMN 1 PIC X(2) VALUE "O5".
           02  LINE 3 PRESENT WHEN WS-K > 1.
               03  COLUMN 1 PIC X(2) VALUE "O3".
       01  DET-P TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "P".
       01  CFO TYPE CF FINAL.
           02  LINE 9 PRESENT WHEN WS-K > 0.
               03  COLUMN 1 PIC X(2) VALUE "F9".
           02  LINE 8 PRESENT WHEN WS-K > 1.
               03  COLUMN 1 PIC X(2) VALUE "F8".
       PROCEDURE DIVISION.
       DECLARATIVES.
       OV SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-LINE-OVERLAP.
       OV-P.
           DISPLAY "OVERLAP " FUNCTION EXCEPTION-STATUS.
       CS SECTION.
           USE BEFORE REPORTING CF-S.
       CS-P.
           MOVE S-CTR TO LC
           DISPLAY "S-CTR=" LC.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT PRO.
           INITIATE R-O.
           MOVE 2 TO WS-K.
           GENERATE DET-O.
           MOVE LINE-COUNTER IN R-O TO LC.
           DISPLAY "LC-O=" LC.
           GENERATE DET-P.
           MOVE LINE-COUNTER IN R-O TO LC.
           DISPLAY "LC-P=" LC.
           TERMINATE R-O.
           DISPLAY "AFTER-TERM".
           CLOSE PRO.
           OPEN OUTPUT PRS.
           INITIATE R-S.
           GENERATE DET-S.
           GENERATE DET-S.
           TERMINATE R-S.
           MOVE 5 TO WS-N.
           INITIATE R-S.
           GENERATE DET-S.
           TERMINATE R-S.
           CLOSE PRS.
           STOP RUN.
