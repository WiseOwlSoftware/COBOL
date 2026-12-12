      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5079-source-redefinition-disjoint-legal
      *> rules: [SR-13.18.53.3-4]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5079 review R1-1 - 1985:XIII.3.20.3 SR5 c forbids "A redefinition or renaming of any part of a control data item".
      *> WS-B redefines WS-A, and its item WS-TAIL (bytes 4-6) shares no byte with the control WS-KEY (bytes 1-3), so the SOURCE
      *> is legal at every edition: the rule is storage overlap, not the shape of the REDEFINES chain.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079DL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079DL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-A.
           05  WS-KEY PIC XXX VALUE "AAA".
           05  WS-OTHER PIC XXX VALUE "BBB".
       01  WS-B REDEFINES WS-A.
           05  FILLER PIC XXX.
           05  WS-TAIL PIC XXX.
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  TYPE IS CONTROL FOOTING WS-KEY LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC XXX SOURCE WS-TAIL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           EXIT PROGRAM.
       END PROGRAM PB5079DL.
      *>--- test
      *> id: pb5079-source-renames-thru-covers-control
      *> rules: [SR-13.18.53.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5079 review R1-1 - 1985:XIII.3.20.3 SR5 c: a renaming of any part of a control data item. WS-R renames
      *> WS-F1 THRU WS-F3, a span that holds the control WS-KEY between its ends. COBOL-2002 and later carry no such rule.
      *> conformance:pb5079-source-renames-thru-covers-control-legal is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079RC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079RC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-A.
           05  WS-F1 PIC XXX VALUE "AAA".
           05  WS-KEY PIC XXX VALUE "BBB".
           05  WS-F3 PIC XXX VALUE "CCC".
       66  WS-R RENAMES WS-F1 THRU WS-F3.
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  TYPE IS CONTROL FOOTING WS-KEY LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(9) SOURCE WS-R.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5079-source-renames-thru-covers-control-legal
      *> rules: [SR-13.18.53.3-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5079 review R1-1 - 1985:XIII.3.20.3 SR5 c: a renaming of any part of a control data item. WS-R renames
      *> WS-F1 THRU WS-F3, a span that holds the control WS-KEY between its ends. COBOL-2002 and later carry no such rule.
      *> conformance:pb5079-source-renames-thru-covers-control is the refused side at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079RL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079RL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-A.
           05  WS-F1 PIC XXX VALUE "AAA".
           05  WS-KEY PIC XXX VALUE "BBB".
           05  WS-F3 PIC XXX VALUE "CCC".
       66  WS-R RENAMES WS-F1 THRU WS-F3.
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  TYPE IS CONTROL FOOTING WS-KEY LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(9) SOURCE WS-R.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM PB5079RL.
      *>--- test
      *> id: pb5079-source-table-disjoint-legal
      *> rules: [SR-13.18.53.3-4]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5079 review R1-1 (second round) - 1985:XIII.3.20.3 SR5 c forbids "A redefinition or renaming of any part
      *> of a control data item", decided over EVERY occurrence of a table item. WS-B redefines WS-A; its table entry WS-E
      *> (OCCURS 2, 3 bytes) holds WS-Q on bytes 2-3 and 5-6, while the control WS-KEY is byte 1. No occurrence of WS-Q
      *> shares a byte with the control (the table WS-E as a whole would), so the SOURCE is legal at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079TD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079TD.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-A.
           05  WS-KEY PIC X VALUE "A".
           05  WS-OTHER PIC X(5) VALUE "BBBBB".
       01  WS-B REDEFINES WS-A.
           05  WS-E OCCURS 2.
               10  WS-P PIC X.
               10  WS-Q PIC XX.
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  TYPE IS CONTROL FOOTING WS-KEY LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC XX SOURCE WS-Q(1).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           EXIT PROGRAM.
       END PROGRAM PB5079TD.
      *>--- test
      *> id: pb5079-source-table-redefines-control
      *> rules: [SR-13.18.53.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5079 review R1-1 (second round) - 1985:XIII.3.20.3 SR5 c forbids "A redefinition or renaming of any part
      *> of a control data item". WS-B redefines WS-A, and its table WS-T (OCCURS 2) lays occurrence 2 on bytes 4-6, the
      *> control WS-KEY: the table item is a redefinition of part of the control data item. COBOL-2002 and later carry no
      *> such rule. conformance:pb5079-source-table-redefines-control-legal is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079TR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079TR.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-A.
           05  WS-F1 PIC XXX VALUE "AAA".
           05  WS-KEY PIC XXX VALUE "BBB".
       01  WS-B REDEFINES WS-A.
           05  WS-T PIC XXX OCCURS 2.
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  TYPE IS CONTROL FOOTING WS-KEY LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC XXX SOURCE WS-T(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5079-source-table-redefines-control-legal
      *> rules: [SR-13.18.53.3-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5079 review R1-1 (second round) - the program 1985:XIII.3.20.3 SR5 c refuses
      *> (conformance:pb5079-source-table-redefines-control): a SOURCE naming a table that redefines the control data item.
      *> COBOL-2002 and later carry no such rule, so it compiles and runs there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079TL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079TL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-A.
           05  WS-F1 PIC XXX VALUE "AAA".
           05  WS-KEY PIC XXX VALUE "BBB".
       01  WS-B REDEFINES WS-A.
           05  WS-T PIC XXX OCCURS 2.
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  TYPE IS CONTROL FOOTING WS-KEY LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC XXX SOURCE WS-T(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM PB5079TL.
      *>--- test
      *> id: pb5775-source-homonym
      *> rules: [SR-13.18.53.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5775. §2023:8.4.2.2.3 SR1 (cite.py: OK): "uniqueness shall be
      *> established through a sequence of qualifiers that precludes any
      *> ambiguity of reference". Working-Storage DFLD and report entry DFLD are two
      *> declarations of one user-defined name, and SOURCE DFLD
      *> names it unqualified: refused; DFLD OF R1 is the report entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5775G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "srchom.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-REC.
           05 DFLD PIC X(3) VALUE "WSV".
       REPORT SECTION.
       RD R1.
       01 DET TYPE IS DETAIL.
           02 LINE PLUS 1.
               03 DFLD COLUMN 1 PIC X(3) VALUE "RPV".
               03 COLUMN 6 PIC X(3) SOURCE DFLD.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPF.
           INITIATE R1.
           GENERATE DET.
           TERMINATE R1.
           CLOSE RPF.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: pb1292_source_forms_85
      *> rules: [SR-13.18.53.3-4, GR-13.18.53.4-1, GR-13.18.54.4-5, FMT-13.18.53.2]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB1292 - the SOURCE clause's identifier-1 in the forms the '85 report writer already has (ISO
      *> 13.18.53), at the rule's INTRODUCING edition: a SUBSCRIPTED identifier, a REFERENCE-MODIFIED identifier and
      *> a SUM COUNTER of the current report. (The forms that need a 2002 construct are
      *> pb1292_source_operand_forms.)
      *>
      *> RULES (cite.py --check, all OK):
      *> 13.18.53.2: the SOURCE operand is `{ identifier-1 | arithmetic-expression-1 }`; an identifier is a
      *> qualified-data-name with subscripts and a reference modification (8.4.3.1.2).
      *> 13.18.53.4 GR1: "If identifier-1 is specified without the ROUNDED phrase, it specifies the sending operand of
      *> an implicit MOVE statement in which the data item referenced by identifier-1 is moved to the printable item."
      *> 13.18.53.3 SR4: "If identifier-1 specifies a report section item, it shall be a report counter identifier
      *> or a sum counter defined in the current report."
      *> 13.18.54.4 GR5: the data-name of an entry containing a SUM clause "is the name of the sum counter".
      *> 13.18.54.4 GR2: the counter "is reset to zero ... at the end of the processing of the report group in which
      *> it is printed".
      *>
      *> DERIVATION (T(1..3) = T1 T2 T3, WS-X = WXYZ, WS-SUB = 3):
      *>   forms line  - WS-T(2) = T2 at column 1; WS-X(2:2) = XY at column 4; WS-T(WS-SUB - 1) = WS-T(2) = T2 at
      *>                 column 7  =>  `T2 XY T2`.
      *>   control footing FINAL - RUNTOT (a SUM entry of a control footing, the only group 1985:XIII.3.19.3 SR3 admits a SUM clause in)
      *>                 sums WS-AMT at each GENERATE (5 then 7), so it holds 12 when the footing is processed; SOURCE RUNTOT reads the
      *>                 sum counter of the current report, 12, on the same line and on the next (the counter resets only at the end
      *>                 of the group, GR2)  =>  `0012 0012` then `     0012`.
      *> Fails (COBOL0899 'a subscripted or reference-modified SOURCE operand ... is not yet implemented',
      *> 'SOURCE RUNTOT does not resolve to a data item') on a binder whose identifier arm looks a NAME up in ordinary
      *> storage.
      *>
      *> THE READ-BACK IS BYTE-WISE: a one-character record on a second SELECT over the report file is legal at every
      *> edition (see pb565_report_repeating_entry).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1292F85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1292f85.txt".
           SELECT CHK ASSIGN TO "pb1292f85.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-SF.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-I   PIC 99 VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       01  WS-TAB.
           05  WS-T PIC X(2) OCCURS 3.
       01  WS-X   PIC X(4) VALUE "WXYZ".
       01  WS-SUB PIC 9 VALUE 3.
       01  WS-AMT PIC 9(4) VALUE 0.
       REPORT SECTION.
       RD  R-SF CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  DET-A TYPE DETAIL.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) SOURCE WS-T(2).
               03  COLUMN 4 PIC X(2) SOURCE WS-X(2:2).
               03  COLUMN 7 PIC X(2) SOURCE WS-T(WS-SUB - 1).
       01  CF-FINAL TYPE CONTROL FOOTING FINAL.
           02  LINE PLUS 1.
               03  RUNTOT COLUMN 1 PIC 9(4) SUM WS-AMT.
               03  COLUMN 6 PIC 9(4) SOURCE RUNTOT.
           02  LINE PLUS 1.
               03  COLUMN 6 PIC 9(4) SOURCE RUNTOT.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "T1" TO WS-T(1).
           MOVE "T2" TO WS-T(2).
           MOVE "T3" TO WS-T(3).
           OPEN OUTPUT PRT.
           INITIATE R-SF.
           MOVE 5 TO WS-AMT.
           GENERATE DET-A.
           MOVE 7 TO WS-AMT.
           GENERATE DET-A.
           TERMINATE R-SF.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           EXIT PROGRAM.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM PB1292F85.
