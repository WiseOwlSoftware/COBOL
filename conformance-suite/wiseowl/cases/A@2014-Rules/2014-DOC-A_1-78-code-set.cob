      *>--- conformance-case
      *> id: 2014-DOC-A_1-78-code-set
      *> rules: [2014-DOC-A.1-78]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:A.1 item 78, the exclusions from restoring "to the
      *> same internal representation" (§2014:13.18.24.3 GR11).
      *> WiseOwl COBOL documents a second one,
      *> docs/conformance/7/DOC-A.1-85.md (b): under a CODE-SET
      *> clause the character of the alphabet's highest code unit,
      *> X"9F" for EBCDIC, reads back as HIGH-VALUE. The other
      *> characters come back the same.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A178C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET EBC IS EBCDIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d14a178c.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
           FORMAT NUMERIC CHARACTER DATA
           CODE-SET IS EBC.
       01 F-REC.
           05 G1.
              10 F-X PIC X(2).
           05 G2.
              10 F-U PIC 99.
           05 G3.
              10 F-S PIC S9 SIGN TRAILING SEPARATE.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE X"9F31" TO G1.
           MOVE "1X" TO G2.
           MOVE "0-" TO G3.
           WRITE F-REC.
           DISPLAY "WRITE " FS.
           CLOSE F.
           OPEN INPUT F.
           MOVE LOW-VALUES TO F-REC.
           READ F AT END DISPLAY "END" END-READ.
           DISPLAY "READ " FS.
           IF G1 (1:1) = HIGH-VALUE AND G1 (2:1) = "1"
               DISPLAY "HIGH-VALUE AFTER" END-IF.
           IF G2 = "1X" DISPLAY "UNSIGNED SAME" END-IF.
           IF G3 = "0-" DISPLAY "NEGATIVE ZERO SAME" END-IF.
           CLOSE F.
           STOP RUN.
