      *>--- conformance-case
      *> id: r85-use-output-of-a-report-file-open-in-output-mode
      *> rules: [1985-GR-XIII.4.8.4-5, 1985-GR-XIII.4.5.4-4]
      *> accept: [85]
      *> requires: [A.3-34, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.8.4 GR5 b: "If OUTPUT is specified, the associated
      *> procedure is executed when the condition described in the USE
      *> statement occurs for any file open in the output mode or in the
      *> process of being opened in the output mode".
      *> The report file is open in the output mode, and an OPEN EXTEND
      *> statement for it is unsuccessful, I-O status 41
      *> (§1985:VII.1.3.5). The only USE statement has the OUTPUT phrase:
      *> the mode in which the file is open selects it, not the phrase of
      *> the unsuccessful statement.
      *> Fails if the phrase of that statement alone selects the
      *> procedure: no USE line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7KUO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "r7kuo.prt" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RPTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       REPORT SECTION.
       RD  R1.
       01  DET TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON OUTPUT.
       D-1-1.
           DISPLAY "USE OUTPUT " FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT RPTF.
           CLOSE RPTF.
           OPEN OUTPUT RPTF.
           DISPLAY "OPEN OUTPUT " FS.
           OPEN EXTEND RPTF.
           STOP RUN.
