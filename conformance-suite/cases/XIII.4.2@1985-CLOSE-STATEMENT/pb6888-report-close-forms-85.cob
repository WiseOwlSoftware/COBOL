      *>--- conformance-case
      *> id: pb6888-report-close-forms-85
      *> rules: [1985-GR-XIII.4.2.4-1, 1985-GR-XIII.4.2.4-4, 1985-GR-XIII.4.2.4-6, 1985-GR-XIII.4.2.4-3, 1985-GR-XIII.4.5.4-2]
      *> accept: [85, 2002, 2014]
      *> requires: [A.3-28, A.3-30, A.3-33, A.3-34, A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB6888. The report-file form of the CLOSE legs of pb140_close_status and pb141_close_forms. Which storage medium
      *> the ASSIGN literal names is the implementor's (§1985:VII.2.3.4 GR3), and the status of an OPEN WITH NO REWIND, a CLOSE REEL,
      *> UNIT or NO REWIND is 07 only when "the referenced file is on a non-reel/unit medium" (§1985:VII.1.3.5), 00 otherwise: each
      *> shows only its status class, 0, successful on every category of report file (§1985:XIII.4.2.4 GR3, table 1). CLOSE REEL and CLOSE
      *> UNIT leave the file open (a GENERATE follows them); CLOSE WITH NO REWIND closes the file, which the OPEN EXTEND that follows
      *> proves (00; an OPEN of an open file ends with 41); each CLOSE updates the I-O status (GR4); a CLOSE without REEL or UNIT
      *> removes the report file from the open mode (GR6, 00). The one critical status of the run, 42 of the CLOSE of a file that is
      *> not in an open mode (GR1: "A CLOSE statement may only be executed for a file in an open mode."), the last statement, is
      *> displayed by the USE procedure, which ends the run unit with STOP RUN (§1985:VII.1.3.5 p3 leaves what follows it to the
      *> implementor). Row XIII.4.5.4-8 (the NO REWIND phrase of OPEN "will be ignored if it does not apply to the storage medium")
      *> is not this test's: whether it applies is the medium's, so no portable program observes it.
      *> kb/Work PB6897: nor is row XIII.4.2.4-2 (the three file categories) this test's: it only defines them, and the 07
      *> that told a category apart is hidden behind the status class, so no portable program shows which category a file is in.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6888RC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB6888RC.TXT"
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-ST PIC XX.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       DECLARATIVES.
       RPT-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RPT-FILE.
       RPT-ERR-PARA.
           DISPLAY "CLOSED-AGAIN " WS-ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P1.
           OPEN OUTPUT RPT-FILE WITH NO REWIND.
           DISPLAY "OPEN-NOREW " WS-ST(1:1).
           INITIATE RPT.
           GENERATE DTL.
           CLOSE RPT-FILE REEL.
           DISPLAY "REEL " WS-ST(1:1).
           CLOSE RPT-FILE UNIT.
           DISPLAY "UNIT " WS-ST(1:1).
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE WITH NO REWIND.
           DISPLAY "NO REWIND " WS-ST(1:1).
           OPEN EXTEND RPT-FILE.
           DISPLAY "REOPEN " WS-ST.
           CLOSE RPT-FILE.
           DISPLAY "CLOSE " WS-ST.
           CLOSE RPT-FILE.
           DISPLAY "NOT REACHED".
           STOP RUN.
