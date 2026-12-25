      *>--- conformance-case
      *> id: c13r-report-item-method-argument-legal
      *> rules: [2002-SR-13.7.5.1.3-p3, 2014-SR-13.8.5.1.3-p3,
      *>     SR-13.8.6.2.3-p3]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The nearest legal form of the report item rule whose violation
      *> is the flagged test
      *> c13r-report-item-group-in-inline-invocation-flagged: that test
      *> is this program with the report group as the argument of the
      *> method, whose formal parameter a group argument conforms to
      *> (§2023:14.8.2.2).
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
       PROGRAM-ID. C13RRIML.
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
           MOVE OBJ :: "M1" (WX) TO W
           DISPLAY W
           STOP RUN.
