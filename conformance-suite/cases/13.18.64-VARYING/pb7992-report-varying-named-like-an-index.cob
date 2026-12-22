      *>--- conformance-case
      *> id: pb7992-report-varying-named-like-an-index
      *> rules: [SR-13.18.64.3-2, 2014-SR-13.18.64.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.64.3 SR2 (§2002:13.16.62.2 SR2, §2014:13.18.64.2
      *> SR2): "Data-name-1 shall not be defined elsewhere in the source
      *> element". §2023:8.3.2.2 (§2002:8.3.1.1.1, §2014:8.3.1.1.1): "Within
      *> a source element, a given user-defined word may be used as only
      *> one type of user-defined word". 
      *> IX is an index-name and data-name-1 of the report's VARYING
      *> clause: COBOL2692, at the table's entry. The legal control is
      *> pb7992_varying_name_elsewhere_and_exception_3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7992B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "P7992B.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPX.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  T. 05 TE PIC X OCCURS 2 INDEXED BY IX.
       REPORT SECTION.
       RD  RPX PAGE LIMIT 20 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 3
                   VARYING IX SOURCE W.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE RPX
           GENERATE DET
           TERMINATE RPX
           CLOSE PRT
           STOP RUN.
