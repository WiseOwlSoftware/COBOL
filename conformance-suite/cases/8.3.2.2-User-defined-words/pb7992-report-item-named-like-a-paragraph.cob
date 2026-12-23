      *>--- conformance-case
      *> id: pb7992-report-item-named-like-a-paragraph
      *> rules: [SR-8.3.2.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:8.3.2.2 (§2002:8.3.1.1.1, §2014:8.3.1.1.1): "Within a
      *> source element, a given user-defined word may be used as only one
      *> type of user-defined word"; §1985:IV.4.2.2.1.1 puts data-names and
      *> paragraph-names in two disjoint sets, and a word "can belong to one
      *> and only one of these disjoint sets". 
      *> ITM is the data-name of
      *> a printable item's entry and a paragraph-name: COBOL2692.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7992G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "P7992G.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPX.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       REPORT SECTION.
       RD  RPX PAGE LIMIT 20 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  ITM COLUMN 1 PIC 9 SOURCE W.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE RPX
           GENERATE DET
           TERMINATE RPX
           CLOSE PRT
           STOP RUN.
       ITM.
           CONTINUE.
