      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIII_3_6_2
      *> rules: [1985-FMT-XIII.3.6.2]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.6.2 (THE CODE CLAUSE). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODETEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           CODE "AB".
       01  DTL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "CODE OK".
           EXIT PROGRAM.
       END PROGRAM CODETEST.
      *>--- test
      *> id: 1985-GR-XIII_3_6_4-1
      *> rules: [1985-GR-XIII.3.6.4-1]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.6.4 GR1 (THE CODE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODETST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO RPTDATA.
           SELECT IN-FILE ASSIGN TO RPTDATA.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 22 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 22 CHARACTERS.
       01  IN-REC.
           05  IN-CODE PIC XX.
           05  IN-REST PIC X(20).
       REPORT SECTION.
       RD  RPT
           CODE "AB".
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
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
           DISPLAY IN-CODE.
           CLOSE IN-FILE.
           EXIT PROGRAM.
       END PROGRAM CODETST.
      *>--- test
      *> id: pb5788_85_code_record_is_code_alone
      *> rules: [1985-GR-XIII.3.6.4-2]
      *> accept: [85]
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
       PROGRAM-ID. PB5788C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5788C.DAT".
           SELECT IN-FILE ASSIGN TO "PB5788C.DAT".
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
           EXIT PROGRAM.
       END PROGRAM PB5788C.
      *>--- test
      *> id: 1985-SR-XIII_3_6_3-1
      *> rules: [1985-SR-XIII.3.6.3-1]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.6.3 SR1 (THE CODE CLAUSE). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2713 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 draft triage
      *> (witnesses-85k): a draft that still mismatched in rerun-85g,
      *> corrected from the rule's text and run to MATCH by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODETST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRTFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT-1.
       REPORT SECTION.
       RD  RPT-1 CODE "A".
       01  TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5475_code_all_literal
      *> rules: [1985-SR-XIII.3.6.3-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5475. §1985:XIII.3.6.3 SR1: "Literal-1 must be a
      *> two-character nonnumeric literal." §1985:IV.4.2.2.2.3: "A
      *> figurative constant may be used whenever 'literal' appears in a
      *> format", and the CODE clause is none of its exceptions; ALL "AB"
      *> not associated with another item is the string of its literal,
      *> two characters, so CODE ALL "AB" is legal and every logical
      *> record of the report file begins with AB (§1985:XIII.3.6.4
      *> GR1). The file is read back: IN-CODE must hold AB and IN-REST
      *> the detail's HELLO. A compiler that refuses the figurative
      *> constant (COBOL2713) fails; one that drops the code shows HELLO
      *> in IN-CODE. The negative twin (CODE SPACE, one character) is
      *> wiseowl/diagnostics/pb5475_code_figurative_one_character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5475A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PB5475A.
           SELECT IN-FILE ASSIGN TO PB5475A.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 22 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 22 CHARACTERS.
       01  IN-REC.
           05  IN-CODE PIC XX.
           05  IN-REST PIC X(20).
       REPORT SECTION.
       RD  RPT
           CODE ALL "AB".
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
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
           DISPLAY IN-CODE.
           DISPLAY IN-REST(1:5).
           CLOSE IN-FILE.
           EXIT PROGRAM.
       END PROGRAM PB5475A.
      *>--- test
      *> id: pb5475_code_figurative_one_character
      *> rules: [1985-SR-XIII.3.6.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5475. §1985:XIII.3.6.3 SR1: "Literal-1 must be a
      *> two-character nonnumeric literal." A figurative constant is
      *> admitted by §1985:IV.4.2.2.2.3, but SPACE not associated with
      *> another item is ONE character, so CODE SPACE is refused at 85
      *> (COBOL2713) by its length, not by its class. The accepted twin
      *> is pb5475_code_all_literal (ALL "AB", two characters).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5475B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PB5475B.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           CODE SPACE.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
