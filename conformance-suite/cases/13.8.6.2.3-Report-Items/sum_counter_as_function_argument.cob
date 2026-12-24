      *>--- conformance-case
      *> id: sum_counter_as_function_argument
      *> rules: [SR-13.8.6.2.3-p3]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:13.8.6.2.3 p3 (SR-13.8.6.2.3-p3): "A
      *> report item referenced in a function identifier or inline
      *> method invocation shall be an elementary report item."
      *> A sum counter is referenced as a function argument, which the
      *> rule allows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPFUNE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "RPFUNE.TXT".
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
           GENERATE DE-GRP
           MOVE FUNCTION INTEGER (R-TOTAL) TO WS-E
           DISPLAY "T=" WS-E
           TERMINATE R1
           CLOSE RPT
           STOP RUN.
