      *>--- conformance-case
      *> id: SR-13_18_64_3-2
      *> rules: [SR-13.18.64.3-2]
      *> accept: {from: 2023}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: it reads the report file back, and that file's report writer logical record structure is the implementor's (§2023:13.4.5.4 GR4).
      *> §2023:13.18.64.3 SR2 (VARYING clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARYRUSE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "VARYRUSE.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "VARYRUSE.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 20 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 20 CHARACTERS.
       01  IN-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  T1-VALS PIC X(3) VALUE "123".
       01  T1-TAB REDEFINES T1-VALS.
           05 T1 PIC 9 OCCURS 3 TIMES.
       01  T2-VALS PIC X(2) VALUE "AB".
       01  T2-TAB REDEFINES T2-VALS.
           05 T2 PIC X OCCURS 2 TIMES.
       REPORT SECTION.
       RD  RPT.
       01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN NUMBER IS 1 PIC 9 OCCURS 3 TIMES STEP 2
              VARYING K SOURCE IS T1(K).
           05 COLUMN NUMBER IS 10 PIC X OCCURS 2 TIMES STEP 1
              VARYING K SOURCE IS T2(K).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DETAIL-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           READ IN-FILE
               AT END DISPLAY "NO RECORD"
           END-READ
           DISPLAY IN-REC(1:11)
           CLOSE IN-FILE
           DISPLAY "DONE"
           STOP RUN.
