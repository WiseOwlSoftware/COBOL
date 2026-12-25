      *>--- conformance-case
      *> id: report_file_named_by_use_open_close_and_when
      *> rules: [SR-13.4.5.3-9, SR-13.18.46.3-3]
      *> accept: {from: 2023}
      *> requires: [A.3-34, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.3 SR9 and §2023:13.18.46.3 SR3: a report file
      *> "may be referenced in the procedure division only by the USE
      *> statement, the WHEN phrase of a PERFORM statement, the CLOSE
      *> statement, or the OPEN statement with the OUTPUT or EXTEND
      *> phrase." Each of the five is here. The CLOSE inside the
      *> PERFORM statement is successful, so its WHEN phrase is not
      *> executed. The last CLOSE is of a file that is not open, I-O
      *> status 42, so the USE procedure is executed; it ends the run
      *> unit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPFREFS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "RPFREFS.RPT" FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       DECLARATIVES.
       RPF-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RPF.
       RPF-ERR-P.
           DISPLAY "USE " ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT RPF
           DISPLAY "OUTPUT " ST
           INITIATE RPT
           GENERATE DL
           TERMINATE RPT
           CLOSE RPF
           DISPLAY "CLOSE " ST
           OPEN EXTEND RPF
           DISPLAY "EXTEND " ST
           PERFORM
               CLOSE RPF
           WHEN EXCEPTION RPF
               DISPLAY "WHEN " ST
           END-PERFORM
           DISPLAY "CLOSE " ST
           CLOSE RPF
           DISPLAY "NOT REACHED"
           STOP RUN.
