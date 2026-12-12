*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb5243-source-with-value
*> rules: [FMT-13.15.2]
*> portable: unverified
*>---
*> kb/Work PB5243 - §1985:XIII.3.9.2 and §2023:13.15.2 print SOURCE, SUM and VALUE as the alternatives of ONE brace;
*>   §1985:XIII.3.22.4 GR1 (cite.py: OK): "The VALUE clause must not conflict with other clauses in the data
*>   description of the item". The entry writes SOURCE and VALUE, which the compiler used to take as a SOURCE
*>   entry, dropping the literal in silence. Refused at every edition; the legal side is
*>   conformance:pb5243_table1_permitted_rows (SOURCE alone, VALUE alone).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5243NA.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB5243NA.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
WORKING-STORAGE SECTION.
01  WS-A PIC 9 VALUE 2.
REPORT SECTION.
RD  R CONTROL IS FINAL.
01  DET TYPE DE LINE PLUS 1.
    05  COLUMN 1 PIC 9 SOURCE WS-A VALUE 5.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
*>--- test
*> id: pb4889_report_unnamed_national_item
*> rules: [FMT-13.15.2, SR-13.15.3-2, SR-13.18.60.3-7]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> ⛔ AN UNNAMED REPORT ITEM MAY BEGIN WITH ITS USAGE WORD (kb/Work PB4889). ISO/IEC 1989:2023 §2023:13.15.2
      *> prints the report group description entry as `level-number [ entry-name-clause ]` followed by its
      *> clauses, one of them `[ USAGE IS ] { DISPLAY | NATIONAL }`: both the entry-name and the words USAGE IS
      *> are optional, so `03 NATIONAL COLUMN 1 PIC N(3) VALUE N"ABC".` is an unnamed USAGE NATIONAL item.
      *>   cite.py: OK  §2023:13.15.2  (General format) "entry-name-clause"
      *> §2023:13.15.3 SR2: "If the entry-name clause is specified, the data-name format or filler format shall be
      *> specified. The entry-name clause shall immediately follow the level-number."
      *>   cite.py: OK  §2023:13.15.3 SR2  (Syntax rules)
      *> §2023:8.9 reserves NATIONAL from 2002, and §2023:8.3.2.1 SR1 bars a reserved word from a user-defined word, so
      *> the word cannot be the entry's name: the clause reading is the only one. The name slot admits a
      *> reservation-gated word, and the parser took NATIONAL as the name and refused it (COBOL0901) — legal
      *> source refused. The data description entry's entry-name predicate (kb/Work PB845) now guards this
      *> entry's name slot too.
      *> §2023:13.18.60.3 SR7: "Only the DISPLAY or NATIONAL phrase may be specified in any USAGE clause associated
      *> with a report group item."
      *>   cite.py: OK  §2023:13.18.60.3 SR7  (Syntax rules)
      *>
      *> DERIVATION (one detail group, three relative lines):
      *>   LINE 1 - an elementary item whose first clause is NATIONAL, then COLUMN, PIC and VALUE: "ABC" at column 1,
      *>     and a DISPLAY item "D" at column 5 (§2023:13.18.14.4 GR3, the printable-size is the columns its
      *>     characters take, one each here as conformance:cases/13.18.14-COLUMN/pb541_report_national_item
      *>     pins) -> "ABC D".
      *>   cite.py: OK  §2023:13.18.14.4 GR3  (General rules)
      *>   LINE 2 - a GROUP entry whose first clause is NATIONAL; its subordinate item has no USAGE clause and is
      *>     national by §2023:13.18.60.4 GR1 (a group's usage applies to each elementary item): SOURCE WN = "PQ".
      *>   LINE 3 - USAGE IS NATIONAL written in full after no name, the same item spelt the long way: "MN".
      *> The national characters are all 7-bit, so the print stream writes them unchanged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4889RUN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb4889run.txt".
           SELECT CHK ASSIGN TO "pb4889run.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-N.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       01  WN      PIC N(2)  VALUE N"PQ".
       REPORT SECTION.
       RD  R-N PAGE LIMIT IS 10 LINES.
       01  DET-N TYPE DE.
           02  LINE PLUS 1.
               03  NATIONAL COLUMN 1 PIC N(3) VALUE N"ABC".
               03  COLUMN 5 PIC X VALUE "D".
           02  NATIONAL LINE PLUS 1.
               03  COLUMN 1 PIC N(2) SOURCE WN.
           02  LINE PLUS 1.
               03  USAGE IS NATIONAL COLUMN 1 PIC N(2) VALUE N"MN".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-N.
           GENERATE DET-N.
           TERMINATE R-N.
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
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D"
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
END PROGRAM PB4889RUN.
*>--- test
*> id: pb4889-report-unnamed-national-at-85
*> rules: [FMT-13.15.2, SR-13.18.60.3-7]
*> portable: unverified
*>---
*> ⛔ THE NEGATIVE BELOW THE INTRODUCING EDITION (kb/Work PB4889). The positive is
*> conformance:cases/13.15-Report-group-description/pb4889_report_unnamed_national_item: from 2002 §2023:8.9 reserves
*> NATIONAL, so `03 NATIONAL COLUMN 1 PIC N(3) VALUE N"ABC".` is an unnamed USAGE NATIONAL item (§2023:13.15.2 prints
*> both the entry-name clause and USAGE IS as optional), and this program compiles clean at 2002, 2014 and 2023.
*> COBOL-85 reserves no NATIONAL and has no national data (a COBOL-2002 introduction, §2023:8.5.2.10 National
*> category), so there the word is the entry's name and the item's PIC N and national literal are refused by the
*> national-data edition gate (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4889N85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb4889n85.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           03  NATIONAL COLUMN 1 PIC N(3) VALUE N"ABC".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-1.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb3517-no-sign-phrase-on-report-item
*> rules: [FMT-13.18.60.2, GR-13.15.4-2, GR-13.18.60.4-11]
*> portable: unverified
*>---
*> ISO 13.18.60.2 prints [ WITH NO SIGN ] only on the PACKED-DECIMAL line;
*> the DISPLAY line prints no phrase. 13.15.4 GR2 makes a report group
*> description entry's USAGE clause the data description entry's clause, so
*> the entry draws COBOL1565 exactly as it does in WORKING-STORAGE
*> (pb3517-no-sign-phrase-on-binary-usage). Before branch review R1-1 of
*> kb/Work PB3517 this program compiled clean and printed 005.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3517R2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb3517r2.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  ITEM-1 COLUMN 1 PIC 9(3) SOURCE W USAGE DISPLAY WITH NO SIGN.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-1.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb3517-sign-phrase-on-report-item
*> rules: [FMT-13.18.60.2, GR-13.15.4-2, GR-13.18.60.4-12]
*> portable: unverified
*>---
*> ISO 13.18.60.2 prints { SIGNED | UNSIGNED } only after BINARY-CHAR,
*> BINARY-SHORT, BINARY-LONG and BINARY-DOUBLE; the DISPLAY line prints no
*> phrase. 13.15.4 GR2: the USAGE clause of a report group description entry
*> is "the same clauses as those that are described under the general format
*> for a data description entry", so the entry draws COBOL4733 exactly as
*> the same entry does in WORKING-STORAGE (pb3517-sign-phrase-on-non-binary-usage).
*> Before branch review R1-1 of kb/Work PB3517 the report reader took the usage
*> word alone: this program compiled clean and printed 005, the phrase ignored.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3517R1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb3517r1.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  ITEM-1 COLUMN 1 PIC 9(3) SOURCE W USAGE DISPLAY UNSIGNED.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-1.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1288-report-blank-when-zero-alphanumeric
*> rules: [GR-13.15.4-2]
*> portable: unverified
*>---
      *> kb/Work PB1288 - ISO 13.15.4 GR2: "the USAGE, PICTURE, BLANK WHEN ZERO and JUSTIFIED clauses are the same clauses as
      *> those that are described under the general format for a data description entry and shall obey the syntax rules and
      *> general rules defined for each clause."   cite.py: OK  13.15.4 2)  (General rules)
      *> 13.18.8.3 SR1: "The BLANK WHEN ZERO clause may be specified only for an elementary item described by its picture
      *> character-string as category numeric-edited or as numeric without the picture symbol 'S'."   cite.py: OK  13.18.8.3 1)
      *> The item is PIC X(3), alphanumeric. The data division's subject screen (kb/Work PB507) ran over the data forest only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1288REPORTBLANKWHE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1288REPORTBLANKWHE.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE.
           03  LINE 1.
               05  COLUMN 1 PIC X(3) BLANK WHEN ZERO SOURCE WA.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1288-report-justified-numeric
*> rules: [GR-13.15.4-2]
*> portable: unverified
*>---
      *> kb/Work PB1288 - ISO 13.15.4 GR2 imports the JUSTIFIED clause's rules into the report group entry.
      *> cite.py: OK  13.15.4 2)  (General rules)
      *> 13.18.32.3 SR3: "The JUSTIFIED clause may be specified only for a data item whose category is alphabetic, alphanumeric,
      *> boolean, or national."   cite.py: OK  13.18.32.3 3)  (Syntax rules)
      *> The item is PIC 99, numeric; it compiled and printed 01.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1288REPORTJUSTIFIE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1288REPORTJUSTIFIE.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE.
           03  LINE 1.
               05  COLUMN 1 PIC 99 JUSTIFIED SOURCE WN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb541-report-usage-comp
*> rules: [GR-13.15.4-2, SR-13.18.60.3-7]
*> portable: unverified
*>---
*> ⛔ THE OTHER HALF OF §2023:13.18.60.3 SR7, AND THE HALF THAT WAS SILENT (kb/Work PB541). The rule reads
*> "Only the DISPLAY or NATIONAL phrase may be specified in any USAGE clause associated with a report group
*> item." conformance:cases/13.18.14-COLUMN/pb541_report_national_item is the admitted side; this is the excluded side, and
*> it is written on a GROUP entry on purpose.
*>
*> A USAGE clause on a report group entry is "associated with" the report group items under it — that is
*> what §2023:13.18.60.4 GR1 says a group-level USAGE clause IS: "If the USAGE clause is specified or implied at
*> a group level, it applies only to each elementary item in the group." Before this, the report binder
*> captured such a clause and handed it only to the printable LEAF, so a group entry's USAGE clause was
*> silently DISCARDED: this program compiled and RAN, printing 1234 from an item the source said was COMP.
*> A rejection is the only answer the rule allows, and it is edition-invariant — SR7 is in the '85 standard
*> unchanged, and neither COMP nor the report group description entry moved since.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB541RUC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb541ruc.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W PIC 9(4) VALUE 1234.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           03  USAGE COMP.
               05  COLUMN 1 PIC 9(4) SOURCE W.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-1.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb565_report_vertical_repetition
*> rules: [GR-13.15.4-3, SR-13.18.35.3-10, GR-13.18.35.4-9, SR-13.18.38.3-25, SR-13.18.38.3-26, GR-13.18.38.4-10, GR-13.18.38.4-11, GR-13.18.38.4-12, GR-13.18.38.4-13, GR-13.18.63.4-22]
*> accept: [2002]
*> portable: unverified
*>---
      *> ⛔ A REPORT GROUP DESCRIPTION ENTRY REPEATS ON EITHER AXIS, AND THE VERTICAL ONE IS THE LINE CLAUSE
      *> (kb/Work PB565). The horizontal (COLUMN) half landed first; an OCCURS clause on an entry that contains
      *> or has subordinate to it a LINE clause was still refused by name (COBOL0899), and so was its twin
      *> the multiple LINE clause — conforming source rejected, with §2023:13.18.35.4 GR9 and §2023:13.18.38.4
      *> GR10c/GR10d/GR12c/GR12d unreachable. This golden pins all four, plus the multiple LINE clause, at the
      *> edition that introduced them.
      *>
      *> THE TWO VEHICLES ARE ONE. §2023:13.18.35.4 GR9: "A multiple LINE clause is functionally equivalent to a LINE
      *> clause with a single operand, together with a simple OCCURS clause whose integer is equal to the number
      *> of operands of the LINE clause, except that the multiple LINE clause allows the report lines to be
      *> defined at unequal vertical intervals." So both drive the SAME subtree replay.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT, line by line. The report has no heading groups and DET-V is the
      *> chronologically first body group since the INITIATE, so no page fit test takes place (§2023:13.18.35.4 GR4)
      *> and the group's first line number is given by §2023:13.18.35.4 GR5a — the first LINE clause is absolute, so
      *> integer-1, line 2. Every subsequent line follows GR7: absolute -> integer-1, relative -> LINE-COUNTER
      *> + integer-2. §2023:13.18.35.3 SR6 orders the group: the absolute lines are ascending and none follows a
      *> relative one.
      *>
      *> LINES 2, 4, 7 — THE MULTIPLE LINE CLAUSE. Three operands, so GR9 makes the entry a repeating entry of
      *> three repetitions at unequal intervals. Its subordinate printable item carries a three-operand VALUE
      *> clause, which §2023:13.18.63.3 SR35 admits because the entry "shall be subordinate to a repeating entry"
      *> with a matching operand count, and §2023:13.18.63.4 GR23 assigns "successive operands … to successive
      *> repeating printable items" => X on line 2, Y on line 4, Z on line 7.
      *>
      *> LINES 9, 11, 14 — A MULTIPLE LINE CLAUSE CARRYING THE PRINTABLE ITEM ITSELF, with a VARYING counter.
      *> §2023:13.18.64.3 SR1 names the multiple LINE clause as a VARYING vehicle, and §2023:13.18.64.4 GR3 fixes the
      *> counter per repetition: FROM 2 BY 3 => 2, 5, 8, printed through PIC 9 at column 1.
      *>
      *> LINES 16, 18, 20 — GR12c OVER AN ABSOLUTE LINE. "If the entry contains a LINE clause, each successive
      *> occurrence is positioned integer-3 lines vertically beneath the preceding occurrence." LINE 16 OCCURS 3
      *> TIMES STEP 2 => 16, 18, 20. §2023:13.18.38.3 SR25a REQUIRES the STEP phrase here: without it every
      *> repetition would print on line 16.
      *>
      *> LINES 21, 22 and 25, 26 — GR12d OVER A GROUP OF RELATIVE LINES. "If the entry is a group entry having
      *> subordinate entries with LINE clauses, report lines in successive occurrences are positioned integer-3
      *> lines vertically beneath the line they occupy in the preceding occurrence." The 02 repeats twice with
      *> STEP 4 over two LINE PLUS 1 entries: LINE-COUNTER is 20, so the first occurrence lands on 21 and 22;
      *> the second is each of those plus 4 — 25 and 26 — which is NOT LINE-COUNTER + 4, because the datum is
      *> the line the preceding OCCURRENCE occupied while LINE-COUNTER holds the last line PRINTED
      *> (§2023:13.18.35.4 GR1).
      *>
      *> LINES 27, 28, 29 — GR10c WITH NO STEP PHRASE. "If the entry also contains a relative LINE clause, each
      *> repetition behaves as though it had the same relative LINE clause", and GR12's closing sentence makes
      *> the relative operand itself the interval: LINE PLUS 1 OCCURS 3 TIMES from LINE-COUNTER 26 => 27, 28,
      *> 29. §2023:13.18.38.3 SR25 leaves the STEP phrase optional here, which is why its absence is the point.
      *>
      *> LINES 30, 31 — THE TWO AXES NESTED, AND §2023:13.18.63.4 GR23's WRAP-AROUND. The outer 02 repeats twice
      *> vertically and its subordinate printable item three times horizontally, so the item has SIX placements
      *> and a three-operand VALUE clause. §2023:13.18.63.3 SR35 admits the count — the operands equal "the number of
      *> repetitions of the repeating entry", 3, and the admissible counts are the prefix products 3 and 6 — and
      *> GR23's closing sentence then governs the rest: "If no further operands remain, assignment begins again
      *> from the first operand." So both lines print A, B, C at columns 1, 3, 5 (STEP 2 over PIC X(1)), the
      *> second line by wrapping. This is the shape that makes that sentence REACHABLE at all: it needs a
      *> repeating entry subordinate to another one, which needed both axes.
      *>
      *> THE READ-BACK IS BYTE-WISE AND NUMBERS THE LINES. A report file's lines are newline-delimited and
      *> ORGANIZATION IS LINE SEQUENTIAL is a COBOL-2023 introduction (§2023:12.4.5.10.3 GR2), so a one-character
      *> record on a second SELECT over the same file reassembles them at every edition. The LINE NUMBER is
      *> what this golden is about, so each printed line is shown with the page line it landed on; the blank
      *> lines between them are §2023:13.18.35.4 GR7's "Any unoccupied lines on the page result in a blank line".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB565RVR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb565rvr.txt".
           SELECT CHK ASSIGN TO "pb565rvr.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-VR.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X VALUE "N".
       01  WS-I    PIC 99 VALUE 0.
       01  WS-L    PIC 99 VALUE 1.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-VR PAGE LIMIT 35 LINES.
       01  DET-V TYPE DE.
           02  LINE 2 4 7.
               03  COLUMN 1 PIC X(1) VALUE "X" "Y" "Z".
           02  LINE 9 11 14 COLUMN 1 PIC 9
               VARYING V FROM 2 BY 3 SOURCE V.
           02  LINE 16 OCCURS 3 TIMES STEP 2.
               03  COLUMN 1 PIC X(3) VALUE "AAA".
           02  OCCURS 2 TIMES STEP 4.
               03  LINE PLUS 1.
                   04  COLUMN 1 PIC X(1) VALUE "P".
               03  LINE PLUS 1.
                   04  COLUMN 1 PIC X(1) VALUE "Q".
           02  LINE PLUS 1 OCCURS 3 TIMES.
               03  COLUMN 1 PIC X(3) VALUE "BBB".
           02  LINE PLUS 1 OCCURS 2 TIMES.
               03  COLUMN 1 PIC X(1) OCCURS 3 TIMES STEP 2
                   VALUE "A" "B" "C".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-VR.
           GENERATE DET-V.
           TERMINATE R-VR.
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
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
               ADD 1 TO WS-L
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY WS-L " [" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
END PROGRAM PB565RVR.
*>--- test
*> id: pb565_report_repeating_entry
*> rules: [GR-13.15.4-3, SR-13.18.38.3-16, SR-13.18.38.3-24, SR-13.18.38.3-25, SR-13.18.38.3-26, SR-13.18.38.3-27, GR-13.18.38.4-10, GR-13.18.38.4-11, GR-13.18.38.4-12, GR-13.18.38.4-13, GR-13.18.63.4-9, GR-13.18.63.4-21, GR-13.18.63.4-22, GR-13.18.64.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> ⛔ A REPORT GROUP DESCRIPTION ENTRY MAY BE A REPEATING ENTRY, AND EVERY REPETITION IS A REAL REPORT
      *> ITEM (kb/Work PB565). Before this, an OCCURS clause anywhere in a report group was refused by name
      *> (COBOL0899) — conforming source rejected — and with it two general rules had no population at all:
      *> §2023:13.18.63.4 GR21's import of GR9 and GR22's OCCURS-DEPENDING suppressor.
      *>
      *> THE CLAUSE. §2023:13.18.38.2 format 3 (the report-writer format, read off the printed general-format
      *> diagram): OCCURS [ integer-1 TO ] integer-2 TIMES [ DEPENDING ON data-name-1 ] [ STEP integer-3 ].
      *> §2023:13.18.38.4 GR10: "If the OCCURS clause is written without any of the optional phrases, it causes the
      *> entry to define integer-2 distinct report items." GR11: "Any PICTURE, USAGE, SIGN, VALUE, JUSTIFIED,
      *> BLANK WHEN ZERO, or GROUP INDICATE clauses have the same effect on each repetition as they would on a
      *> single data item without the OCCURS clause."
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT, line by line.
      *>
      *> LINE 1 — an absolute COLUMN with STEP. §2023:13.18.38.4 GR12a: "If the entry contains a COLUMN clause, each
      *> successive occurrence is printed at a horizontal distance integer-3 columns to the right of the
      *> preceding occurrence." COLUMN 1, PIC X(3), OCCURS 3 TIMES STEP 4 ⇒ leftmost columns 1, 5, 9, and
      *> §2023:13.18.63.4 GR21's GR9 ("A VALUE clause specified in a data description entry that contains an OCCURS
      *> clause … causes every occurrence of the associated data item to be assigned the specified value")
      *> puts AAA in all three ⇒ `AAA AAA AAA`. (§2023:13.18.38.3 SR25c REQUIRES the STEP phrase here: an absolute
      *> COLUMN would otherwise print every repetition in the same column.)
      *>
      *> LINE 2 — a relative COLUMN, no STEP. GR12's closing sentence: "If no STEP phrase is specified, the
      *> vertical or horizontal interval between successive occurrences is defined by the relative LINE or
      *> COLUMN numbers, respectively, specified in the corresponding report section entries." COLUMN PLUS 1
      *> against the §2023:13.18.14.4 GR7 horizontal counter (0 at line start): leftmost 0+1 = 1, counter becomes
      *> 1+3-1 = 3 (GR9), leftmost 3+1 = 4, counter 6, leftmost 7 ⇒ BBB at 1, 4, 7 ⇒ `BBBBBBBBB`.
      *>
      *> LINE 3 — a repeated GROUP entry: GR9's OTHER leg, "or in an entry that is subordinate to an OCCURS
      *> clause". The 03 is a group entry with two subordinate printable items at COLUMN 1 and COLUMN 5,
      *> OCCURS 2 TIMES STEP 10; GR12b: "printable items in each successive occurrence are positioned
      *> integer-3 columns to the right of the column they occupy in the preceding occurrence" ⇒ DDD at 1 and
      *> 11, EEE at 5 and 15 ⇒ `DDD EEE   DDD EEE`.
      *>
      *> LINE 4 — OCCURS … DEPENDING. §2023:13.18.38.4 GR13: data-name-1 "is evaluated just before the processing
      *> for the first LINE clause of the report group… If the value of data-name-1 is in the range integer-1
      *> to (integer-2 - 1), the OCCURS clause has the same effect as an OCCURS clause with no TO or DEPENDING
      *> phrases and with an integer-2 equal to the current value of data-name-1." WS-N = 2 lies in 1 … 3, so
      *> two of the four repetitions appear: CCC at columns 1 and 5 ⇒ `CCC CCC`. §2023:13.18.63.4 GR22 names "an
      *> OCCURS clause with the DEPENDING phrase" as a suppressor of the item's appearance, and GR23's last
      *> sentence keeps the suppressed ones ASSIGNED ("VALUE operands are nevertheless assigned to them, even
      *> though they are not printed"). §2023:13.18.38.3 SR27 is why this entry is written LAST in the group.
      *>
      *> LINE 5 — VARYING over the OCCURS vehicle. §2023:13.18.64.3 SR1 names the OCCURS clause as a vehicle for the
      *> VARYING clause, and §2023:13.18.64.4 GR3 fixes the counter per repetition: "For the first occurrence, the
      *> value of arithmetic-expression-1 is moved to data-name-1… For the second and subsequent occurrences,
      *> the value of arithmetic-expression-2 is added to data-name-1." FROM 2 BY 3 ⇒ 2, 5, 8; the counter is
      *> the source item (GR4 NOTE) into PIC 9 at columns 1, 4, 7 (STEP 3) ⇒ `2  5  8`.
      *>
      *> THE READ-BACK IS BYTE-WISE ON PURPOSE. A report file's lines are newline-delimited, and
      *> `ORGANIZATION IS LINE SEQUENTIAL` — the natural reader — is a COBOL-2023 introduction (§2023:12.4.5.10.3
      *> GR2), so it cannot appear in a COBOL-2002 program at all (kb/Work PB688 removed exactly that from an
      *> '85 report golden). A one-character record on a second SELECT over the same file is legal at every
      *> edition and reassembles each line, so this golden pins the CONTENT at the rule's INTRODUCING edition
      *> rather than only its acceptance.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB565RRE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb565rre.txt".
           SELECT CHK ASSIGN TO "pb565rre.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-RE.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-N   PIC 9 VALUE 2.
       01  WS-I   PIC 99 VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-RE PAGE LIMIT 20 LINES.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(3) OCCURS 3 TIMES STEP 4 VALUE "AAA".
           02  LINE PLUS 1.
               03  COLUMN PLUS 1 PIC X(3) OCCURS 3 TIMES VALUE "BBB".
           02  LINE PLUS 1.
               03  OCCURS 2 TIMES STEP 10.
                   04  COLUMN 1 PIC X(3) VALUE "DDD".
                   04  COLUMN 5 PIC X(3) VALUE "EEE".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 3
                   VARYING K FROM 2 BY 3 SOURCE K.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(3) OCCURS 1 TO 4 TIMES
                   DEPENDING ON WS-N STEP 4 VALUE "CCC".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-RE.
           GENERATE DET-A.
           TERMINATE R-RE.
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
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D"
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
END PROGRAM PB565RRE.
*>--- test
*> id: pb853-report-column-no-operand
*> rules: [SR-13.15.3-10]
*> portable: unverified
*>---
      *> A PRINTABLE ENTRY WITH A COLUMN CLAUSE AND NO OPERAND (kb/Work PB853), the PICTURE-BEARING shape.
      *> ISO/IEC 1989:2023 §2023:13.15.3 SR10: "Every elementary entry with a COLUMN clause shall also contain
      *> either a SOURCE, VALUE or SUM clause." The rule had no site, and the binder FABRICATED the missing
      *> operand — a figurative SPACE sender — so this entry printed 000 (and once aborted the run unit).
      *> Its PICTURE-less twin is pb853-report-column-no-operand-no-picture; both must draw the SR10
      *> diagnostic, not the SR12 PICTURE one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB853CNO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb853cno.txt".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF REPORT IS RPT.
       REPORT SECTION.
       RD RPT.
       01 DET TYPE DE LINE PLUS 1.
          03 COLUMN 1  PIC 999.
          03 COLUMN 16 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRTF
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE PRTF
           STOP RUN.
*>--- test
*> id: pb853-report-column-no-operand-no-picture
*> rules: [SR-13.15.3-10]
*> portable: unverified
*>---
      *> A PRINTABLE ENTRY WITH A COLUMN CLAUSE AND NO OPERAND (kb/Work PB853), the PICTURE-LESS shape.
      *> ISO/IEC 1989:2023 §2023:13.15.3 SR10: "Every elementary entry with a COLUMN clause shall also contain
      *> either a SOURCE, VALUE or SUM clause." This shape used to be refused only by accident, under the
      *> SR12 PICTURE rule's staging code (COBOL0899); SR10 is the rule that decides it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB853CNP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb853cnp.txt".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF REPORT IS RPT.
       REPORT SECTION.
       RD RPT.
       01 DET TYPE DE LINE PLUS 1.
          03 COLUMN 1.
          03 COLUMN 6 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRTF
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE PRTF
           STOP RUN.
