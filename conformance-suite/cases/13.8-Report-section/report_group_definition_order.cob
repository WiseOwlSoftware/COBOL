      *>--- conformance-case
      *> id: report_group_definition_order
      *> rules: [SR-13.8.5-p2, SR-13.8.6.2.3-2, 2002-SR-13.7.4-p2,
      *>    2014-SR-13.8.4-p2, 2002-SR-13.7.5.1.3-2,
      *>    2014-SR-13.8.5.1.3-2, GR-13.8.6.3-p1, 2002-GR-13.7.5.2-p1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:13.8.5 p2 (SR-13.8.5-p2): "The report
      *> groups associated with the report are specified immediately
      *> following the report description entry. If several report
      *> groups are specified, the order in which they are defined is
      *> not significant."
      *> The groups are defined footing, detail, page heading, report
      *> heading; they are still produced in the order RH PH DE CF.
      *> Each group's USE BEFORE REPORTING procedure shows its name as
      *> the group is produced, so the test does not read the report
      *> file, whose record structure is the implementor's
      *> (§2023:13.4.5.4 GR4). Producing in definition order fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGORDER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "RGORDER.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES
           HEADING 1 FIRST DETAIL 5.
       01  CF-GRP TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05 COLUMN 1 PIC XX VALUE "CF".
       01  DE-GRP TYPE DETAIL.
           05 DE-LINE LINE PLUS 1.
              10 DE-PART.
                 15 COLUMN 1 PIC XX VALUE "DE".
       01  PH-GRP TYPE PAGE HEADING LINE 2.
           05 COLUMN 1 PIC XX VALUE "PH".
       01  RH-GRP TYPE REPORT HEADING LINE 1.
           05 COLUMN 1 PIC XX VALUE "RH".
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-SEC SECTION.
           USE BEFORE REPORTING CF-GRP.
       CF-P.
           DISPLAY "CF".
       DE-SEC SECTION.
           USE BEFORE REPORTING DE-GRP.
       DE-P.
           DISPLAY "DE".
       PH-SEC SECTION.
           USE BEFORE REPORTING PH-GRP.
       PH-P.
           DISPLAY "PH".
       RH-SEC SECTION.
           USE BEFORE REPORTING RH-GRP.
       RH-P.
           DISPLAY "RH".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE DE-GRP
           TERMINATE R1
           CLOSE RPT
           STOP RUN.
