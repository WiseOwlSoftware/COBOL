      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f07_03
      *> rules: [1985-SR-VI.5.6.3-1]
      *> accept: [85]
      *>---
      *> §1985:VI.5.6.3 SR1 - "The JUSTIFIED clause can be specified
      *> only at the elementary item level." JUST-A and JUST-B are
      *> elementary items of group WS-G that carry JUSTIFIED (and JUST,
      *> SR2); the compiler must accept them. §1985:VI.5.6.4 GR1 gives
      *> what each MOVE stores: a shorter sender is aligned at the
      *> rightmost position with space fill (line 1: "[    AB]"), a
      *> longer one loses its leftmost characters (line 2: "[CDEFGH]").
      *> Line 3 shows the group holds both items, right-justified, in
      *> place. A compiler that refuses the clause on an elementary
      *> item, or ignores it ("[AB    ]", "[ABCDEF]"), fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0703.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-G.
           05  JUST-A  PIC X(6) JUSTIFIED RIGHT.
           05  JUST-B  PIC X(6) JUST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO JUST-A.
           MOVE "ABCDEFGH" TO JUST-B.
           DISPLAY "[" JUST-A "]".
           DISPLAY "[" JUST-B "]".
           DISPLAY "[" WS-G "]".
           EXIT PROGRAM.
       END PROGRAM G85F0703.
      *>--- test
      *> id: pb5850-report-element-justified
      *> rules: [1985-SR-VI.5.6.3-1]
      *> accept: [85]
      *> output-file: {name: pb5850j.txt, expected: pb5850-report-element-justified.exp}
      *>---
      *> The control of pb5850-report-group-justified: JUSTIFIED RIGHT
      *> on the elementary entry COLUMN 1 PIC X(6). When the receiving
      *> item is larger than the sending item, "the data is aligned at
      *> the rightmost character position in the data item with space
      *> fill for the leftmost character positions" (§1985:VI.5.6.4
      *> GR1, cite.py --check: OK), so the report line is two spaces
      *> then ABCD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5850B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb5850j.txt".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       01 Z PIC 9(3) VALUE 0.
       REPORT SECTION.
       RD RPT PAGE LIMIT 20.
       01 DETL TYPE DETAIL.
          05 LINE 1.
             10 COLUMN 1 PIC X(6) JUSTIFIED RIGHT SOURCE W.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PRTF.
           INITIATE RPT. GENERATE DETL. TERMINATE RPT.
           CLOSE PRTF.
           DISPLAY "RAN".
           EXIT PROGRAM.
       END PROGRAM PB5850B.
      *>--- test
      *> id: pb5850-report-group-justified
      *> rules: [1985-SR-VI.5.6.3-1]
      *> portable: unverified
      *>---
      *> §1985:VI.5.6.3 SR1 (cite.py --check: OK): "The JUSTIFIED
      *> clause can be specified only at the elementary item level";
      *> §1985:XIII.3.9.4 GR2 (cite.py --check: OK) makes the Report
      *> Writer's JUSTIFIED clause the Nucleus clause, and the group
      *> formats of §1985:XIII.3.9.2 (formats 1 and 2) print no
      *> JUSTIFIED clause. LINE 1 JUSTIFIED RIGHT has a COLUMN entry
      *> below it, so it is a group entry and the program is refused
      *> with COBOL2247 (kb/Work PB5850); it compiled and ran.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5850A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb5850j.txt".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       01 Z PIC 9(3) VALUE 0.
       REPORT SECTION.
       RD RPT PAGE LIMIT 20.
       01 DETL TYPE DETAIL.
          05 LINE 1 JUSTIFIED RIGHT.
             10 COLUMN 1 PIC X(4) SOURCE W.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PRTF.
           INITIATE RPT. GENERATE DETL. TERMINATE RPT.
           CLOSE PRTF.
           DISPLAY "RAN".
           STOP RUN.
