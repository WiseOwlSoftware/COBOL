      *>--- conformance-case
      *> id: report_group_item_as_inline_argument_refused
      *> rules: [SR-13.8.6.2.3-p3]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:13.8.6.2.3 p3 (SR-13.8.6.2.3-p3): "A
      *> report item referenced in a function identifier or inline
      *> method invocation shall be an elementary report item."
      *> The one violation is a group report item as the argument of an
      *> inline method invocation.
       IDENTIFICATION DIVISION.
       CLASS-ID. SHOWER.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE P RETURNING R.
           COMPUTE R = P * 2.
       END METHOD TWICE.
       END FACTORY.
       END CLASS SHOWER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPINL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SHOWER.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "RPINL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99 VALUE 7.
       01  WS-E PIC ZZZ9.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL.
       01  DE-GRP TYPE DETAIL LINE PLUS 1.
           05 R-NUM COLUMN 1 PIC 99 SOURCE WS-A.
       01  TOTAL-LINE TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05 R-TOTAL COLUMN 1 PIC 9(4) SUM R-NUM.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE DE-GRP
      *> refused: the next line passes a group report item
           MOVE SHOWER :: "TWICE" (TOTAL-LINE) TO WS-E
           DISPLAY "T=" WS-E
           TERMINATE R1
           CLOSE RPT
           STOP RUN.
       END PROGRAM RPINL.
