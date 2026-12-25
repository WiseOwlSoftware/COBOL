      *>--- conformance-case
      *> id: c13r-report-item-group-in-inline-invocation-flagged
      *> rules: [2002-SR-13.7.5.1.3-p3, 2014-SR-13.8.5.1.3-p3,
      *>     SR-13.8.6.2.3-p3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-report-item-method-argument-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.8.6.2.3 "A report item referenced in a function
      *> identifier or inline method invocation shall be an elementary
      *> report item."
      *> T1, a report group, is referenced in an inline method
      *> invocation.
       IDENTIFICATION DIVISION.
       CLASS-ID. C13RRIMC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P-IN PIC X(5).
       01  P-OUT PIC X.
       PROCEDURE DIVISION USING P-IN RETURNING P-OUT.
           MOVE "Z" TO P-OUT.
       END METHOD M1.
       END OBJECT.
       END CLASS C13RRIMC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RRI02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C13RRIMC
           CLASS BASE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c13rritm2.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  F REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WX PIC X(5) VALUE "ABCDE".
       01  W PIC X.
       01  OBJ USAGE OBJECT REFERENCE C13RRIMC.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT 60 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           05 R-NUM COLUMN 1 PIC 9(3) VALUE 7.
       01  T1 TYPE CF FINAL LINE PLUS 1.
           05 R-TOTAL COLUMN 1 PIC 9(5) SUM R-NUM.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE C13RRIMC "NEW" RETURNING OBJ
<<         MOVE OBJ :: "M1" (T1) TO W
           DISPLAY W
           STOP RUN.
