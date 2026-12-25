      *>--- conformance-case
      *> id: l1c29-sort-file-not-sd-control
      *> rules: [SR-14.9.40.3-4, 2014-SR-14.9.36.2-4,
      *>    2014-SR-9.1.16-p2, 2002-SR-14.8.36.2-4, 1985-SR-XI.4.4.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of l1c29-sort-file-not-sd: file-name-1 is described in
      *> a sort-merge file description entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C29G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT UF ASSIGN TO "L1C29GI.DAT".
           SELECT GF ASSIGN TO "L1C29GO.DAT".
           SELECT WF ASSIGN TO "L1C29GW.DAT".
           SELECT SF ASSIGN TO "L1C29GS.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  UF.
       01  UF-REC PIC X(4).
       FD  GF.
       01  GF-REC PIC X(4).
       FD  WF.
       01  WR.
           05 WK PIC X(1).
           05 WV PIC X(3).
       SD  SF.
       01  SR PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT UF
           MOVE "1234" TO UF-REC
           WRITE UF-REC
           CLOSE UF
           SORT SF ON ASCENDING KEY SR
               USING UF
               GIVING GF.
           DISPLAY "DONE"
           STOP RUN.
