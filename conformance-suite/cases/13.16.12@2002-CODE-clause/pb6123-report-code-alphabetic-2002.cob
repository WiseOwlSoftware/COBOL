      *>--- conformance-case
      *> id: pb6123-report-code-alphabetic-2002
      *> rules: [2002-SR-13.16.12.2-2, 2002-GR-13.16.12.3-1]
      *> accept: [2002]
      *> requires: [A.1-159]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6123 - §2002:13.16.12.2 SR2: "Identifier-1 shall represent an alphanumeric data item", and §2002:8.5.2.1:
      *>   "Where an alphabetic data item is not expressly permitted, the alphabetic data item is treated as though it were an
      *>   alphanumeric data item." So the PIC AA item RCODE is a legal identifier-1 at COBOL-2002, and its two characters stand
      *>   first in the record of the one report line (§2002:13.16.12.3 GR1). The file is read back character by character, line
      *>   terminators dropped. COBOL-2014 withdrew the sentence (§2014:E.2): pb6123-report-code-alphabetic-refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6123C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb6123c.txt".
           SELECT CHK ASSIGN TO "pb6123c.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-B.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X VALUE "N".
       01  RCODE   PIC AA VALUE "QZ".
       REPORT SECTION.
       RD  R-B CODE IS RCODE.
       01  DE-B TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DD".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R-B.
           GENERATE DE-B.
           TERMINATE R-B.
           CLOSE RPT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                     IF CHK-REC NOT = X"0A" AND CHK-REC NOT = X"0D"
                       DISPLAY CHK-REC WITH NO ADVANCING
                     END-IF
               END-READ
           END-PERFORM.
           CLOSE CHK.
           DISPLAY " ".
           STOP RUN.
