      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5242-code-is-85
      *> rules: [FMT-13.18.12.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5242 - a 2002 report writer form, refused at 85
      *> with COBOL0900 and accepted from COBOL-2002.
      *> §1985:XIII.3.6.2 prints the clause as `CODE literal-1`, with
      *> no IS; ISO/IEC 1989:2002 13.16.12.1 prints `CODE IS {literal-1
      *> | identifier-1}`.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5242C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb5242c.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WN PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  R1 CODE IS "AB"
           PAGE LIMIT IS 10 LINES.
       01  DA TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DA.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
      *>--- test
      *> id: pb5788-code-longer-than-record
      *> rules: [GR-13.18.12.4-1, GR-13.18.12.4-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5788. §1985:XIII.3.6.4 GR1: "literal-1 is automatically
      *> placed in the first two character positions of each report writer
      *> logical record" (§2023:13.18.12.4 GR1 likewise). RECORD CONTAINS 1
      *> gives a record that cannot hold the two characters of CODE "AB":
      *> refused at every edition. conformance:pb5788_code_record_is_code_alone
      *> is the legal side, a record of exactly the code's size.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5788B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5788B.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 1 CHARACTERS
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           CODE "AB".
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5788_code_record_is_code_alone
      *> rules: [GR-13.18.12.4-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5788. §1985:XIII.3.6.4 GR2 and §2023:13.18.12.4 GR2: the
      *> CODE characters "are not included in the descriptions of the lines
      *> in the report, but are included in the logical record size". The
      *> FD's RECORD CONTAINS 2 makes every record 2 positions, and CODE "AB"
      *> takes both: the line has no position left, so each record is AB.
      *> A compiler that gives the line one position anyway writes ABW, a
      *> record of 3 characters: read back with RECORD CONTAINS 3, the third
      *> character of the first record is the W of the line, where it must be
      *> the first character of the host's line end. (The line end, one
      *> character or two, is the host's: the test reads only whether the
      *> third character is the W.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5788A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5788A.DAT".
           SELECT IN-FILE ASSIGN TO "PB5788A.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 2 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 3 CHARACTERS.
       01  IN-REC.
           05  IN-CODE PIC XX.
           05  IN-THIRD PIC X.
       REPORT SECTION.
       RD  RPT
           CODE "AB".
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           OPEN INPUT IN-FILE.
           READ IN-FILE
               AT END DISPLAY "NO RECORD"
           END-READ.
           DISPLAY "[" IN-CODE "]".
           IF IN-THIRD = "W"
               DISPLAY "LONG"
           ELSE
               DISPLAY "SHORT"
           END-IF.
           CLOSE IN-FILE.
           GOBACK.
       END PROGRAM PB5788A.
      *>--- test
      *> id: pb5078-code-identifier
      *> rules: [SR-13.18.12.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5078 - 1985:XIII.3.6.2 prints the CODE clause as `CODE literal-1` (cite.py: OK): an identifier is not a form of the
      *> COBOL-85 clause. COBOL-2002 and later add identifier-1 (2023:13.18.12.2).
      *> conformance:pb5078-code-identifier-legal is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5078EN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5078EN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-CODE PIC XX VALUE "AB".
       REPORT SECTION.
       RD  RPT CODE WS-CODE.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5078-code-identifier-legal
      *> rules: [SR-13.18.12.3-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5078 - 1985:XIII.3.6.2 prints the CODE clause as `CODE literal-1` (cite.py: OK): an identifier is not a form of the
      *> COBOL-85 clause. COBOL-2002 and later add identifier-1 (2023:13.18.12.2).
      *> conformance:pb5078-code-identifier is the refused side at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5078EL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5078EL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-CODE PIC XX VALUE "AB".
       REPORT SECTION.
       RD  RPT CODE WS-CODE.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM PB5078EL.
      *>--- test
      *> id: pb5078-code-one-character
      *> rules: [SR-13.18.12.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5078 - 1985:XIII.3.6.3 SR1: "Literal-1 must be a two-character nonnumeric literal." (cite.py: OK).
      *> CODE "A" is one character. COBOL-2002 and later ask only for an alphanumeric literal (2023:13.18.12.3 SR1).
      *> conformance:pb5078-code-one-character-legal is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5078DN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5078DN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT CODE "A".
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5078-code-one-character-legal
      *> rules: [SR-13.18.12.3-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5078 - 1985:XIII.3.6.3 SR1: "Literal-1 must be a two-character nonnumeric literal." (cite.py: OK).
      *> CODE "A" is one character. COBOL-2002 and later ask only for an alphanumeric literal (2023:13.18.12.3 SR1).
      *> conformance:pb5078-code-one-character is the refused side at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5078DL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5078DL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT CODE "A".
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM PB5078DL.
      *>--- test
      *> id: pb5475_code_all_symbolic_character
      *> rules: [SR-13.18.12.3-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5475, review R1-2. 2023:8.3.3.6.3 SR1: "A figurative
      *> constant may be used whenever 'literal' appears in a format",
      *> and ALL symbolic-character-1 (2023:12.3.7.4 GR11 a) is a
      *> figurative constant of one alphanumeric character: CODE ALL SYM
      *> is the one character 66 stands for, so each record begins with
      *> B and HELLO follows at position 2 (read back as IN-REST).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5475S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM IS 66.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5475S.TXT".
           SELECT IN-FILE ASSIGN TO "PB5475S.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 11 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 11 CHARACTERS.
       01  IN-REC.
           05  IN-CODE PIC X.
           05  IN-REST PIC X(10).
       REPORT SECTION.
       RD  RPT CODE ALL SYM.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           OPEN INPUT IN-FILE.
           READ IN-FILE
               AT END DISPLAY "NO RECORD".
           DISPLAY IN-REST(1:5).
           CLOSE IN-FILE.
           GOBACK.
       END PROGRAM PB5475S.
      *>--- test
      *> id: pb5475_code_figurative_constant
      *> rules: [SR-13.18.12.3-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5475. 2023:8.3.3.6.3 SR1: "A figurative constant may
      *> be used whenever 'literal' appears in a format" (cite.py: OK),
      *> and 2023:13.18.12.3 SR1 asks only for an alphanumeric literal,
      *> which a figurative constant's value is (2023:8.3.3.6.4 GR1).
      *> CODE SPACE, a figurative constant other than ALL literal-1, is
      *> one character long (2023:8.3.3.6.4 GR3b), so each logical record begins with one
      *> space and the detail's HELLO follows at position 2: the file is
      *> read back and IN-REST holds HELLO. A compiler that refuses the
      *> figurative constant (COBOL2713) fails; one that gives it two
      *> positions shows a shifted HELLO. conformance:cases/
      *> XIII.3.6@1985-CODE-CLAUSE/pb5475_code_figurative_one_character
      *> is the refused side at COBOL-85, where SR1 asks two characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5475C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5475C.TXT".
           SELECT IN-FILE ASSIGN TO "PB5475C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 11 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 11 CHARACTERS.
       01  IN-REC.
           05  IN-CODE PIC X.
           05  IN-REST PIC X(10).
       REPORT SECTION.
       RD  RPT CODE SPACE.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           OPEN INPUT IN-FILE.
           READ IN-FILE
               AT END DISPLAY "NO RECORD".
           DISPLAY IN-REST(1:5).
           CLOSE IN-FILE.
           GOBACK.
       END PROGRAM PB5475C.
      *>--- test
      *> id: pb5523_code_all_national_symbolic_character
      *> rules: [SR-13.18.12.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5523. "Literal-1 shall be an alphanumeric literal."
      *> (2023:13.18.12.3 SR1). A symbolic character declared SYMBOLIC
      *> CHARACTERS FOR NATIONAL is a national figurative constant:
      *> "When NATIONAL is specified, the value of figurative constant
      *> symbolic-character-1 is the internal representation of the
      *> character at ordinal position integer-1 in the native national
      *> character set" (2023:12.3.7.4 GR11 c). CODE ALL SYM names a
      *> national literal-1, so it is refused as CODE ALL N"B" is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5523N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS FOR NATIONAL SYM IS 66.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5523N.TXT".
           SELECT IN-FILE ASSIGN TO "PB5523N.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 11 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 11 CHARACTERS.
       01  IN-REC.
           05  IN-CODE PIC X.
           05  IN-REST PIC X(10).
       REPORT SECTION.
       RD  RPT CODE ALL SYM.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           OPEN INPUT IN-FILE.
           READ IN-FILE
               AT END DISPLAY "NO RECORD".
           DISPLAY IN-REST(1:5).
           CLOSE IN-FILE.
           STOP RUN.
      *>--- test
      *> id: pb1129_rd_code_literal
      *> rules: [SR-13.18.12.3-1, GR-13.18.12.4-1, GR-13.18.12.4-2, FMT-13.14.2, FMT-13.18.12.2]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB1129 - the RD CODE clause (ISO 13.18.12), literal form. It was refused COBOL0899 in every form.
      *>
      *> RULES (cite.py --check, all OK):
      *> 13.18.12.4 GR1: "When the CODE clause is specified, literal-1 or identifier-1 is automatically placed in
      *> the first characters of each logical record written to the report file for this report."
      *> 13.18.12.4 GR2: "The characters occupied by literal-1 or identifier-1 are not included in the
      *> descriptions of the lines in the report, but are included in the logical record size."
      *> 13.18.12.3 SR1: "Literal-1 shall be an alphanumeric literal."
      *>
      *> DERIVATION. CODE "A1" puts A1 at positions 1-2 of every record, and the line description does NOT
      *> count it: COLUMN 1 is the first character AFTER the code, so "HELLO" occupies record positions 3-7,
      *> position 8 (line column 6) is blank, and the digit of COLUMN 7 stands at record position 9. Two GENERATEs
      *> with WS-N 1 then 2 give the two records A1HELLO 1 and A1HELLO 2. The report has no PAGE clause
      *> (13.18.39.4 GR2 a)), so only the printed lines are asserted; all-space lines are skipped.
      *> GR2 ("... but are included in the logical record size"): the FD says RECORD CONTAINS 10 CHARACTERS, so the
      *> record is the 2 code characters PLUS an 8-column line. The third item, COLUMN 9 "ZZ", would stand in
      *> columns 9-10 of the line - record positions 11-12, past the record - so it does not print at all. An
      *> engine that counted the code outside the record would print A1HELLO 1 ZZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1129L.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1129l.txt".
           SELECT CHK ASSIGN TO "pb1129l.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-A RECORD CONTAINS 10 CHARACTERS.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-N    PIC 9     VALUE 0.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(12) VALUE SPACES.
       REPORT SECTION.
       RD  R-A CODE "A1".
       01  DE-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(5) VALUE "HELLO".
           02  COLUMN 7 PIC 9 SOURCE WS-N.
           02  COLUMN 9 PIC XX VALUE "ZZ".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R-A.
           MOVE 1 TO WS-N.
           GENERATE DE-A.
           MOVE 2 TO WS-N.
           GENERATE DE-A.
           TERMINATE R-A.
           CLOSE RPT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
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
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB1129L.
      *>--- test
      *> id: pb1050_reports_share_file
      *> rules: [SR-13.18.12.3-3, GR-13.18.12.4-1, GR-13.18.46.4-1, FMT-13.18.46.2]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB1050 - one file description entry naming SEVERAL reports (ISO 13.18.46). `REPORTS ARE R-A R-B` was
      *> refused COBOL0899 "multiple reports on one file ... not yet implemented".
      *>
      *> RULES (cite.py --check, all OK):
      *> 13.18.46.4 GR1: "The presence of more than one report-name-1 indicates that more than one report may be
      *> written to the file."
      *> 13.18.46.3 SR1/SR2: each report-name-1 is the subject of a report description entry and appears in only one
      *> REPORT clause (here: both RDs, once each).
      *> 13.18.12.1: the CODE clause "specifies one or more characters used to separate multiple reports written to
      *> the same file", and 13.18.12.4 GR1 puts them in the first characters of each logical record of the report.
      *> 13.18.12.3 SR3: the CODE clause is specified for EACH report of the file (both RDs carry one).
      *>
      *> DERIVATION. Both reports are INITIATEd and TERMINATEd independently and are not divided into pages. A
      *> GENERATE writes one logical record for its detail, led by its report's code: the codes are what separate
      *> the two reports' records on the one file. GENERATE order DE-A (1), DE-B (1), DE-B (2), DE-A (2) therefore
      *> writes, in this order, the records "A-" + "AAA" + blank + "1", "B-" + "BBB" + blank + "1", "B-" + "BBB" + blank +
      *> "2" and "A-" + "AAA" + blank + "2": A-AAA 1, B-BBB 1, B-BBB 2, A-AAA 2. (A COBOL-85 code is a two-character literal, 1985:XIII.3.6.3 SR1.) Blank lines (each report positions
      *> its own LINE-COUNTER) are not asserted: only the records are, and all-space lines are skipped.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1050RF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1050rf.txt".
           SELECT CHK ASSIGN TO "pb1050rf.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORTS ARE R-A R-B.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-N    PIC 9     VALUE 0.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(12) VALUE SPACES.
       REPORT SECTION.
       RD  R-A CODE "A-".
       01  DE-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "AAA".
           02  COLUMN 5 PIC 9 SOURCE WS-N.
       RD  R-B CODE "B-".
       01  DE-B TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "BBB".
           02  COLUMN 5 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R-A.
           INITIATE R-B.
           MOVE 1 TO WS-N.
           GENERATE DE-A.
           GENERATE DE-B.
           MOVE 2 TO WS-N.
           GENERATE DE-B.
           GENERATE DE-A.
           TERMINATE R-A.
           TERMINATE R-B.
           CLOSE RPT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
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
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB1050RF.
