      *>--- conformance-case
      *> id: pb7992-report-group-named-like-a-file
      *> rules: [SR-8.3.2.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:8.3.2.2 (§2002:8.3.1.1.1, §2014:8.3.1.1.1): "Within a
      *> source element, a given user-defined word may be used as only one
      *> type of user-defined word"; §1985:IV.4.2.2.1.1 puts data-names and
      *> file-names in two disjoint sets, and a word "can belong to one
      *> and only one of these disjoint sets". 
      *> PRT is a file-name and the
      *> data-name of a report group description entry: COBOL2692.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7992F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "P7992F.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPX.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       REPORT SECTION.
       RD  RPX CONTROL IS W PAGE LIMIT 20 LINES.
       01  PRT TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 SOURCE W.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE RPX
           GENERATE RPX
           TERMINATE RPX
           CLOSE PRT
           STOP RUN.
