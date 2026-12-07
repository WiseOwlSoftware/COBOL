      *>--- conformance-case
      *> id: pb6888-report-close-forms-85
      *> rules: [1985-GR-XIII.4.2.4-1, 1985-GR-XIII.4.2.4-2, 1985-GR-XIII.4.2.4-4, 1985-GR-XIII.4.2.4-6, 1985-GR-XIII.4.5.4-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB6888. The report-file form of the CLOSE legs of pb140_close_status and pb141_close_forms. A report file on disk is a
      *> non-reel/unit file (§1985:XIII.4.2.4 GR2 a), so the NO REWIND phrase of the OPEN OUTPUT "will be ignored if it does not apply
      *> to the storage medium on which the file resides" (§1985:XIII.4.5.4 GR8) and the OPEN is successful, 07; CLOSE REEL and CLOSE
      *> UNIT leave the file open and succeed with 07; CLOSE WITH NO REWIND likewise ignores the phrase and closes the file, 07, which the OPEN
      *> EXTEND that follows proves (00; an OPEN of an open file ends with 41); each CLOSE updates the I-O status (GR4); a CLOSE without
      *> REEL or UNIT removes the report file from the open mode (GR6, 00). The one critical status of the run, 42 of the CLOSE of a file
      *> that is not in an open mode (GR1: "A CLOSE statement may only be executed for a file in an open mode."), the last statement,
      *> is displayed by the USE procedure, which ends the run unit with STOP RUN (§1985:VII.1.3.5 p3 leaves what follows it to the
      *> implementor).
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
           DISPLAY "OPEN-NOREW " WS-ST.
           INITIATE RPT.
           GENERATE DTL.
           CLOSE RPT-FILE REEL.
           DISPLAY "REEL " WS-ST.
           CLOSE RPT-FILE UNIT.
           DISPLAY "UNIT " WS-ST.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE WITH NO REWIND.
           DISPLAY "NO REWIND " WS-ST.
           OPEN EXTEND RPT-FILE.
           DISPLAY "REOPEN " WS-ST.
           CLOSE RPT-FILE.
           DISPLAY "CLOSE " WS-ST.
           CLOSE RPT-FILE.
           DISPLAY "NOT REACHED".
           STOP RUN.
