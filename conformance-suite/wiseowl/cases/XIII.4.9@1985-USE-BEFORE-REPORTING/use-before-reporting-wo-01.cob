      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb6746-use-before-reporting-not-a-report-group
      *> rules: [1985-SR-XIII.4.9.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB6746. §1985:XIII.4.9.3 SR2: "Identifier-1 must reference a
      *> report group." CF-X names no report group (the program's only report
      *> group is DET-A). The rule is §2002:14.8.45.2 SR9, §2014:14.9.45.2 SR9
      *> and §2023:14.9.49.3 SR9 in the later editions. The test: the refusal
      *> COBOL0897 cites the rule of the edition in force, which
      *> EditionCitationNetDriftTests asks of this id at each edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6746UB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "pb6746.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPTF REPORT IS RPT.
       REPORT SECTION.
       RD RPT PAGE LIMIT 30 HEADING 1 FIRST DETAIL 2 LAST DETAIL 25.
       01 DET-A TYPE DETAIL LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE BEFORE REPORTING CF-X.
       D1P.
           DISPLAY "USE".
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           STOP RUN.
