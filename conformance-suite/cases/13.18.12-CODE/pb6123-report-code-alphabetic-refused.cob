      *>--- conformance-case
      *> id: pb6123-report-code-alphabetic-refused
      *> rules: [2014-SR-13.18.12.2-2, SR-13.18.12.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6123 - §2014:13.18.12.2 SR2 and §2023:13.18.12.3 SR2: "Identifier-1 shall reference an alphanumeric data
      *>   item". RCODE is PIC AA, category alphabetic, and from COBOL-2014 on no sentence treats an alphabetic item as an
      *>   alphanumeric one (§2014:E.2), so the CODE clause is refused at 2014 and 2023; the 2002 twin is
      *>   pb6123-report-code-alphabetic-2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6123D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb6123d.txt".
           SELECT CHK ASSIGN TO "pb6123d.txt".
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
