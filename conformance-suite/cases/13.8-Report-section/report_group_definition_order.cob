      *>--- conformance-case
      *> id: report_group_definition_order
      *> rules: [SR-13.8.5-p2]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:13.8.5 p2 (SR-13.8.5-p2): "The report
      *> groups associated with the report are specified immediately
      *> following the report description entry. If several report
      *> groups are specified, the order in which they are defined is
      *> not significant."
      *> The groups are defined footing, detail, page heading, report
      *> heading; the output is still in the order RH PH DE CF. Printing
      *> in definition order fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGORDER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "RGORDER.TXT".
           SELECT BACKF ASSIGN TO "RGORDER.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       FD  BACKF.
       01  BACK-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES
           HEADING 1 FIRST DETAIL 5.
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05 COLUMN 1 PIC XX VALUE "CF".
       01  DE-GRP TYPE DETAIL.
           05 DE-LINE LINE PLUS 1.
              10 DE-PART.
                 15 COLUMN 1 PIC XX VALUE "DE".
       01  TYPE PAGE HEADING LINE 2.
           05 COLUMN 1 PIC XX VALUE "PH".
       01  TYPE REPORT HEADING LINE 1.
           05 COLUMN 1 PIC XX VALUE "RH".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE DE-GRP
           TERMINATE R1
           CLOSE RPT
           OPEN INPUT BACKF
           PERFORM UNTIL WS-EOF = "Y"
               READ BACKF
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "[" BACK-REC(1:2) "]"
               END-READ
           END-PERFORM
           CLOSE BACKF
           STOP RUN.
