      *>--- conformance-case
      *> id: 2014-DOC-A_1-78-signs
      *> rules: [2014-DOC-A.1-78, 2014-GR-13.18.24.3-11]
      *> accept: [2014]
      *> requires: [2014-A.3-17, 2014-A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:A.1 item 78, the exclusions from restoring "to the
      *> same internal representation" (§2014:13.18.24.3 GR11). No
      *> exclusion WiseOwl COBOL documents
      *> (docs/conformance/7/DOC-A.1-85.md) is about a sign, so an
      *> operational sign in an accepted form other than the one a
      *> store writes comes back as it was: "12" in S99, X"123F" in
      *> S9(3) packed and X"123C" in unsigned 9(3) packed.
      *> NOT PORTABLE: an implementor may exclude them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A178S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d14a178s.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
           FORMAT NUMERIC CHARACTER DATA.
       01 F-REC.
           05 G1.
              10 F-N PIC S99.
           05 G2.
              10 F-P PIC S9(3) PACKED-DECIMAL.
           05 G3.
              10 F-U PIC 9(3) PACKED-DECIMAL.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "12" TO G1.
           MOVE X"123F" TO G2.
           MOVE X"123C" TO G3.
           IF F-N IS NUMERIC DISPLAY "N NUMERIC" END-IF.
           IF F-N = 12 DISPLAY "N = 12" END-IF.
           IF F-P IS NUMERIC DISPLAY "P NUMERIC" END-IF.
           IF F-P = 123 DISPLAY "P = 123" END-IF.
           IF F-U IS NUMERIC DISPLAY "U NUMERIC" END-IF.
           WRITE F-REC.
           DISPLAY "WRITE " FS.
           CLOSE F.
           MOVE LOW-VALUES TO F-REC.
           OPEN INPUT F.
           READ F AT END DISPLAY "END" END-READ.
           DISPLAY "READ " FS.
           DISPLAY "G1=[" G1 "]".
           IF G2 = X"123F" DISPLAY "P SAME" END-IF.
           IF G2 = X"123C" DISPLAY "P NOW C" END-IF.
           IF G3 = X"123C" DISPLAY "U SAME" END-IF.
           IF G3 = X"123F" DISPLAY "U NOW F" END-IF.
           CLOSE F.
           STOP RUN.
