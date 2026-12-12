*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb957-next-group-exceeds-page-limit
*> rules: [SR-13.18.37.3-1]
*> portable: unverified
*>---
      *> A NEXT GROUP INTEGER BEYOND THE PAGE LIMIT (kb/Work PB957).
      *> ISO/IEC 1989:2023 §2023:13.18.37.3 SR1: "Integer-1 and integer-2 shall not exceed the page limit, or
      *> 9999 if the report is not divided into pages." PAGE LIMIT 20, integer-2 30.
      *> Drawn on COBOL2284 (report-next-group-clause-rule).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB957NPL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb957npl.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 20 LINES.
       01  DET TYPE DE NEXT GROUP PLUS 30.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "X".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRTF
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE PRTF
           STOP RUN.
*>--- test
*> id: pb957-next-group-absolute-unpaged
*> rules: [SR-13.18.37.3-3]
*> portable: unverified
*>---
      *> AN ABSOLUTE NEXT GROUP IN A REPORT THAT IS NOT DIVIDED INTO PAGES (kb/Work PB957).
      *> ISO/IEC 1989:2023 §2023:13.18.37.3 SR3: "If the report is not divided into pages, only the relative
      *> form of the clause may be specified." The RD has no PAGE clause.
      *> Drawn on COBOL2284 (report-next-group-clause-rule).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB957NAU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb957nau.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DE NEXT GROUP 5.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "X".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRTF
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE PRTF
           STOP RUN.
*>--- test
*> id: pb957-next-group-body-outside-region
*> rules: [SR-13.18.37.3-6]
*> portable: unverified
*>---
      *> AN ABSOLUTE NEXT GROUP OF A BODY GROUP ABOVE THE FIRST DETAIL LINE (kb/Work PB957).
      *> ISO/IEC 1989:2023 §2023:13.18.37.3 SR6b: "If the current report group is a body group, integer-1
      *> shall lie between the FIRST DETAIL integer and the FOOTING integer, inclusive." FIRST DETAIL 5,
      *> integer-1 3.
      *> Drawn on COBOL2284 (report-next-group-clause-rule).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB957NBR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb957nbr.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 20 LINES FIRST DETAIL 5.
       01  DET TYPE DE NEXT GROUP 3.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "X".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRTF
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE PRTF
           STOP RUN.
*>--- test
*> id: pb957-next-group-page-footing-absolute
*> rules: [SR-13.18.37.3-6]
*> portable: unverified
*>---
      *> AN ABSOLUTE NEXT GROUP OF A PAGE FOOTING AT ITS OWN LAST LINE (kb/Work PB957).
      *> ISO/IEC 1989:2023 §2023:13.18.37.3 SR6c: "If the current report group is a page footing, integer-1
      *> shall be greater than the minimum last line number of the report group." The footing's last line
      *> is 17 and integer-1 is 17.
      *> Drawn on COBOL2284 (report-next-group-clause-rule).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB957NFA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb957nfa.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 20 LINES FOOTING 16.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "X".
       01  PFG TYPE PF NEXT GROUP 17.
           02  LINE 17.
               03  COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRTF
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE PRTF
           STOP RUN.
*>--- test
*> id: pb957-next-group-report-heading-absolute
*> rules: [SR-13.18.37.3-6]
*> portable: unverified
*>---
      *> AN ABSOLUTE NEXT GROUP OF A REPORT HEADING THAT REACHES THE FIRST DETAIL LINE (kb/Work PB957).
      *> ISO/IEC 1989:2023 §2023:13.18.37.3 SR6a: "If the current report group is a report heading,
      *> integer-1 shall be greater than the minimum last line number of the report group and less than
      *> the FIRST DETAIL integer." FIRST DETAIL 5, integer-1 5.
      *> Drawn on COBOL2284 (report-next-group-clause-rule).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB957NRA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb957nra.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 20 LINES FIRST DETAIL 5.
       01  RHG TYPE RH NEXT GROUP 5.
           02  LINE 1.
               03  COLUMN 1 PIC X VALUE "R".
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "X".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRTF
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE PRTF
           STOP RUN.
*>--- test
*> id: pb957-next-group-page-footing-relative
*> rules: [SR-13.18.37.3-7]
*> portable: unverified
*>---
      *> A RELATIVE NEXT GROUP OF A PAGE FOOTING BEYOND THE PAGE LIMIT (kb/Work PB957).
      *> ISO/IEC 1989:2023 §2023:13.18.37.3 SR7b: "If the current report group is a page footing, the
      *> minimum last line number of the report group plus integer-2 shall not exceed the page limit."
      *> The footing's last line is 19, integer-2 is 2, the page limit is 20.
      *> Drawn on COBOL2284 (report-next-group-clause-rule).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB957NFR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb957nfr.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 20 LINES FOOTING 16.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "X".
       01  PFG TYPE PF NEXT GROUP PLUS 2.
           02  LINE 19.
               03  COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRTF
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE PRTF
           STOP RUN.
*>--- test
*> id: pb957-next-group-report-heading-relative
*> rules: [SR-13.18.37.3-7]
*> portable: unverified
*>---
      *> A RELATIVE NEXT GROUP OF A REPORT HEADING THAT REACHES THE FIRST DETAIL LINE (kb/Work PB957).
      *> ISO/IEC 1989:2023 §2023:13.18.37.3 SR7a: "If the current report group is a report heading, the
      *> minimum last line number of the report group plus integer-2 shall be less than the FIRST DETAIL
      *> integer." The heading's last line is 3, integer-2 is 2, FIRST DETAIL is 5: 3 + 2 is not less.
      *> Drawn on COBOL2284 (report-next-group-clause-rule).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB957NRR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb957nrr.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 20 LINES FIRST DETAIL 5.
       01  RHG TYPE RH NEXT GROUP + 2.
           02  LINE 3.
               03  COLUMN 1 PIC X VALUE "R".
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "X".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRTF
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE PRTF
           STOP RUN.
