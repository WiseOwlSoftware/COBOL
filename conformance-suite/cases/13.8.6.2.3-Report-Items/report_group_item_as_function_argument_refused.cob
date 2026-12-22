      *>--- conformance-case
      *> id: report_group_item_as_function_argument_refused
      *> rules: [SR-13.8.6.2.3-p3]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:13.8.6.2.3 p3 (SR-13.8.6.2.3-p3): "A
      *> report item referenced in a function identifier or inline
      *> method invocation shall be an elementary report item."
      *> The one violation is FUNCTION LENGTH (TOTAL-LINE): a group
      *> report item that is no sum counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPFUNG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "RPFUNG.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99 VALUE 7.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL.
       01  DE-GRP TYPE DETAIL LINE PLUS 1.
           05 R-NUM COLUMN 1 PIC 99 SOURCE WS-A.
       01  TOTAL-LINE TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05 R-TOTAL COLUMN 1 PIC 9(4) SUM R-NUM.
       PROCEDURE DIVISION.
      *> refused: the next line references a group report item
           MOVE FUNCTION LENGTH (TOTAL-LINE) TO WS-A
           STOP RUN.
