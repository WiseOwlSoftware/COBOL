      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIII_3_2_2
      *> rules: [1985-FMT-XIII.3.2.2]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.2.2 (THE FILE DESCRIPTION ENTRY). A refusal: the
      *> rule forbids line 10 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL5506 there; a compiler that accepts it
      *> fails. Placed from written and run by the 1985 audit's drafts
      *> pass (a draft that mismatched on an older build, re-run to
      *> MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           LABEL RECORDS ARE IGNORED
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb6027-report-fd-data-records-85
      *> rules: [1985-FMT-XIII.3.2.2]
      *> portable: unverified
      *>---
      *> kb/Work PB6027. The report file's file description entry
      *> (1985:XIII.3.2.2, and with EXTERNAL and GLOBAL 1985:X.4.2.2
      *> Format 3, both rendered from the printed pages) prints BLOCK
      *> CONTAINS, RECORD, LABEL RECORDS, VALUE OF, CODE-SET and REPORT,
      *> and no DATA RECORDS clause, which only the sequential, relative
      *> and indexed entries print (1985:VII.3.2.2, VIII.3.2.2, IX.3.2.2).
      *> 1985:XIII.3.2.3 SR4: "No record description entries may follow
      *> the file description entry for a report file." So DATA RECORD
      *> IS X is refused at 85 as a clause the format does not contain
      *> (COBOL2604). COBOL-2002 deleted the clause (COBOL0903 there).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6027A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb6027a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF DATA RECORD IS X REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  DA TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PRTF.
           INITIATE R1.
           GENERATE DA.
           TERMINATE R1.
           CLOSE PRTF.
           STOP RUN.
      *>--- test
      *> id: g85_f17_09
      *> rules: [1985-GR-XIII.3.2.4-1]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.2.4 GR1 - a report file's FD associates file-name-1
      *> with a file connector. Two report files, each with its own FD,
      *> REPORT clause and FILE STATUS item: OPEN OUTPUT of RPT-FA sets
      *> ST-A to 00 and leaves ST-B as XX (a shared connector would update
      *> both, §1985:VII.2.5.4 GR2); each report is produced and each file
      *> closes with 00. The report records' layout on the medium is
      *> implementor-defined (§1985:XIII.3.2.4 GR2), so it is not read back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1709.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FA ASSIGN TO "G85F17PA.TXT"
               FILE STATUS IS ST-A.
           SELECT RPT-FB ASSIGN TO "G85F17PB.TXT"
               FILE STATUS IS ST-B.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FA
           REPORT IS RPT-A.
       FD  RPT-FB
           REPORT IS RPT-B.
       WORKING-STORAGE SECTION.
       01  ST-A PIC XX.
       01  ST-B PIC XX.
       REPORT SECTION.
       RD  RPT-A.
       01  DL-A TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "AAAAA".
       RD  RPT-B.
       01  DL-B TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "BBBBB".
       PROCEDURE DIVISION.
       P1.
           MOVE "XX" TO ST-A.
           MOVE "XX" TO ST-B.
           OPEN OUTPUT RPT-FA.
           DISPLAY "OPEN A " ST-A " B " ST-B.
           OPEN OUTPUT RPT-FB.
           DISPLAY "OPEN B " ST-A " B " ST-B.
           INITIATE RPT-A RPT-B.
           GENERATE DL-A.
           GENERATE DL-B.
           TERMINATE RPT-A RPT-B.
           MOVE "XX" TO ST-A.
           MOVE "XX" TO ST-B.
           CLOSE RPT-FA.
           DISPLAY "CLOSE A " ST-A " B " ST-B.
           CLOSE RPT-FB.
           DISPLAY "CLOSE B " ST-A " B " ST-B.
           EXIT PROGRAM.
       END PROGRAM G85F1709.
      *>--- test
      *> id: 1985-GR-XIII_3_2_4-3
      *> rules: [1985-GR-XIII.3.2.4-3]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.2.4 GR3 (THE FILE DESCRIPTION ENTRY). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFD01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO RPTOUT
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           BLOCK CONTAINS 1 RECORDS
           RECORD CONTAINS 80 CHARACTERS
           LABEL RECORDS ARE STANDARD
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM RWFD01.
      *>--- test
      *> id: pb5299-value-of-table-element-report
      *> rules: [1985-GR-XIII.3.2.4-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5299. With the exception of the REPORT clause, the
      *> clauses of a report file's FD take their Sequential I-O meaning
      *> (§1985:XIII.3.2.4 GR3), so its VALUE OF clause is the sequential
      *> FD's: data-name-1 "cannot be subscripted" (§1985:VII.3.9.3 SR1)
      *> and a table element is never written without a subscript
      *> (§1985:IV.4.3.8.2.3 SR4). Refused at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5299RPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R2 ASSIGN TO "pb5299p.txt" FILE STATUS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  R2
           VALUE OF FILE-ID E
           REPORT RPT.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  T. 05 E PIC X(10) OCCURS 2 TIMES.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DE LINE PLUS 1.
           05 COLUMN 1 PIC X(12) VALUE "ABCDEFGHIJKL".
       PROCEDURE DIVISION.
       P.  STOP RUN.
      *>--- test
      *> id: 1985-GR-XIII_3_2_4-4
      *> rules: [1985-GR-XIII.3.2.4-4]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.2.4 GR4 (THE FILE DESCRIPTION ENTRY). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT1.
       REPORT SECTION.
       RD  RPT1.
       01  DETL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT1.
           GENERATE DETL.
           TERMINATE RPT1.
           CLOSE RPT-FILE.
           DISPLAY "REPORT DONE".
           EXIT PROGRAM.
       END PROGRAM RWFD.
      *>--- test
      *> id: g85_bf22_04
      *> rules: [1985-SR-XIII.3.2.3-2]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.2.3 SR2 - the clauses after file-name-1 in any order
      *> (report file). RULE (cite.py OK): "The clauses which follow
      *> file-name-1 may appear in any order." The printed order
      *> (§1985:XIII.3.2.2) is BLOCK, RECORD, LABEL, VALUE OF, CODE-SET,
      *> REPORT (REPORT printed last, carrying the period). REP-F writes
      *> them REVERSED: REPORT / LABEL / RECORD / BLOCK, so REPORT is
      *> first and BLOCK ends the entry. The program must translate at
      *> 85 and the REPORT clause must still take effect. DERIVATION:
      *> §1985:XIII.4.4.4 GR1b and GR1c (both cite.py OK): INITIATE sets
      *> "LINE-COUNTER is set to zero." and "PAGE-COUNTER is set to
      *> one." -> PC=01 LC=00 (moved to PIC 99). GENERATE and TERMINATE
      *> then run: DONE. The report file's record structure is the
      *> implementor's (§1985:XIII.3.2.4 GR2, cite.py OK), so the file's
      *> content is not compared.
      *> A leg fails if REPORT first is refused or the report-name it
      *> names is not tied to RPT (INITIATE would not run).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2204.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REP-F ASSIGN TO "G85BF224.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  REP-F
           REPORT IS RPT
           LABEL RECORDS ARE OMITTED
           RECORD CONTAINS 20 CHARACTERS
           BLOCK CONTAINS 1 RECORDS.
       WORKING-STORAGE SECTION.
       01  WS-PC PIC 99.
       01  WS-LC PIC 99.
       01  WS-PC-E PIC Z9.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT REP-F.
           INITIATE RPT.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "PC=" WS-PC-E " LC=" WS-LC-E.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE REP-F.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM G85BF2204.
      *>--- test
      *> id: 1985-SR-XIII_3_2_3-5
      *> rules: [1985-SR-XIII.3.2.3-5]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.2.3 SR5 (THE FILE DESCRIPTION ENTRY). A refusal:
      *> the rule forbids line 17 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL2371 there; a compiler that accepts
      *> it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFD5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
