      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5073-index-name-declared-twice-85
      *> rules: [SR-8.4.2.2.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB5073 - 1985:VI.5.8.3 SR14: "Index-name-1 must be a unique word within the program." (cite.py: OK). The rule is
      *>   unconditional: IX is the index-name of two tables and is never referenced. COBOL-2002 and later qualify an index-name
      *>   (2023:8.4.2.2.3 SR6), so conformance:pb5073_index_name_twice_qualified is the legal side at 2002 and later.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5073X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAB.
           05  ELT PIC X OCCURS 3 TIMES INDEXED BY IX.
           05  ELU PIC X OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: pb5073_index_name_twice_qualified
      *> rules: [SR-8.4.2.2.3-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5073 - the LEGAL side at COBOL-2002 and later of 1985:VI.5.8.3 SR14 ("Index-name-1 must be a unique word within the
      *> program."): 2023:8.4.2.2.3 SR6 qualifies an index-name by its table, so two tables may each declare IX.
      *> conformance:negative/pb5073-index-name-declared-twice-85 is the refusal at COBOL-85.
      *> RULE: cite.py --check "§2023:8.4.2.2.3 SR6" "The qualification of an index-name may include the name of the table with
      *>   which the index-name is associated" -> OK.
      *> DERIVATION. IX OF TAB1 is the index of E1, set to occurrence 2, so E1(2) receives "B" and E1 reads ".B."; IX OF TAB2 is
      *> set to 3, so E2(3) receives "C" and E2 reads "..C".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5073Y.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAB1.
           05  E1 PIC X VALUE "." OCCURS 3 TIMES INDEXED BY IX.
       01  TAB2.
           05  E2 PIC X VALUE "." OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       P1.
           SET IX OF TAB1 TO 2
           SET IX OF TAB2 TO 3
           MOVE "B" TO E1 (IX OF TAB1)
           MOVE "C" TO E2 (IX OF TAB2)
           DISPLAY E1 (1) E1 (2) E1 (3)
           DISPLAY E2 (1) E2 (2) E2 (3)
           GOBACK.
       END PROGRAM PB5073Y.
      *>--- test
      *> id: pb5091-duplicate-paragraph-declaration-lines
      *> rules: [SR-8.4.2.2.3-7]
      *>---
      *> kb/Work PB5091. §2023:8.4.2.2.3 SR7: "If explicitly
      *> referenced, a paragraph-name shall not be duplicated within a
      *> section." P1 is declared twice in S1: on line 21, whose first
      *> sentence is three lines below it (a blank and a comment line
      *> between), and on line 25 with no sentence at all. The refusal
      *> names both declarations by the lines of their paragraph-names:
      *> the message used to say "at line 24" for the first and gave no
      *> line for the second.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5091SL.
       PROCEDURE DIVISION.
       S1 SECTION.
       P0.
           PERFORM P1.
           STOP RUN.
       P1.

      * A COMMENT LINE
           DISPLAY "A".
       P1.
      *>--- test
      *> id: pb5166-linage-counter-visible-files-2014
      *> rules: [SR-8.4.2.2.3-8]
      *> portable: unverified
      *>---
      *> kb/Work PB5166, §2014:8.4.1.1.2 SR8 (§2023:8.4.2.2.3 SR8): the register may be
      *> referenced "within the source element in which the reference to
      *> LINAGE-COUNTER occurs", so the container's GLOBAL LINAGE file
      *> (PFILE1, visible in the contained program) and the contained
      *> program's own PFILE2 make two, and the unqualified reference is
      *> refused from 2014. At 85 and 2002 the same text is legal (§2002:8.4.1.1.2 SR6)
      *> (pb5166-linage-counter-own-entries-1985).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5166C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE1 ASSIGN TO "PB5166C1.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  PFILE1 IS GLOBAL LINAGE IS 20 LINES.
       01  P1-REC PIC X(20).
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB5166D".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5166D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE2 ASSIGN TO "PB5166C2.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  PFILE2 LINAGE IS 30 LINES.
       01  P2-REC PIC X(20).
       PROCEDURE DIVISION.
       IN-PARA.
           OPEN OUTPUT PFILE2.
           DISPLAY LINAGE-COUNTER.
           CLOSE PFILE2.
           EXIT PROGRAM.
       END PROGRAM PB5166D.
       END PROGRAM PB5166C.
      *>--- test
      *> id: pb5787-linage-counter-nearest-container-2014
      *> rules: [SR-8.4.2.2.3-8]
      *> portable: unverified
      *>---
      *> The contained program P5789D has no LINAGE file of its own, and its
      *> containers P5789A and P5789B each declare a GLOBAL LINAGE file.
      *> §2014:8.4.1.1.2 SR8 (§2023:8.4.2.2.3 SR8): the register "may be referenced within
      *> the source element in which the reference to LINAGE-COUNTER occurs", so
      *> both containers' GLOBAL files are visible and two make an unqualified
      *> reference ambiguous: refused from 2014 (COBOL5997), unlike at 85 and 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5789A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT AF ASSIGN TO "P5789AAF.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD AF IS GLOBAL LINAGE IS 10 LINES.
       01 AR PIC X(4).
       PROCEDURE DIVISION.
       PA.
           OPEN OUTPUT AF.
           MOVE "AAAA" TO AR. WRITE AR.
           CALL "P5789B".
           CLOSE AF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5789B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT BF ASSIGN TO "P5789BBF.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD BF IS GLOBAL LINAGE IS 20 LINES.
       01 BR PIC X(4).
       PROCEDURE DIVISION.
       PB.
           OPEN OUTPUT BF.
           MOVE "BBBB" TO BR. WRITE BR. WRITE BR. WRITE BR.
           DISPLAY "B UNQ=" LINAGE-COUNTER.
           CALL "P5789D".
           CLOSE BF.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5789D.
       PROCEDURE DIVISION.
       PD.
           DISPLAY "D UNQ=" LINAGE-COUNTER.
           EXIT PROGRAM.
       END PROGRAM P5789D.
       END PROGRAM P5789B.
       END PROGRAM P5789A.
      *>--- test
      *> id: pb1456_other_report_counters_85
      *> rules: [SR-8.4.2.2.3-9, SR-8.4.2.2.3-10, SR-8.4.3.1.3-12, SR-8.4.3.15.3-2, FMT-8.4.3.15.2, 1985-SR-IV.4.3.8.1-L2.10, 1985-GR-XIII.3.5.5-1, 1985-SR-XIII.3.5.5-3, 1985-GR-XIII.3.5.6-1, 1985-SR-XIII.3.5.6-3]
      *> accept: [85]
      *>---
      *> kb/Work PB1456 + PB1049 - a report-section SOURCE may name the LINE-COUNTER or PAGE-COUNTER of ANOTHER
      *> report, qualified by its report-name (ISO 8.4.2.2.3 SR9/SR10), at the rule's INTRODUCING edition ('85).
      *>
      *> RULES (cite.py --check, all OK):
      *> 8.4.2.2.3 SR9: "LINE-COUNTER shall be qualified each time it is referenced in the procedure division if more
      *> than one report description entry is specified in the source element. In the report section, an unqualified
      *> reference to LINE-COUNTER is qualified implicitly by the name of the report in whose report description entry
      *> the reference is made. Whenever the LINE-COUNTER of a different report is referenced, LINE-COUNTER shall be
      *> qualified explicitly by the report-name associated with the different report." SR10 is its PAGE-COUNTER twin.
      *> 8.4.3.15.3 SR1: "In the report section, PAGE-COUNTER and LINE-COUNTER may be referenced only in a SOURCE
      *> clause." 13.18.53.3 SR4: a report counter identifier is admitted in a SOURCE clause.
      *> 8.4.3.15.1: the counters "exist independently for each report" (each report has its own PAGE-COUNTER and
      *> LINE-COUNTER; INITIATE sets PAGE-COUNTER to 1 and LINE-COUNTER to 0, 14.9.21.4 GR1).
      *>
      *> DERIVATION (two reports on two files, PAGE LIMIT 30 LINES each, so each detail line is the first body line of
      *> its page at line 1, then line 2):
      *>   D1 (R1: own PAGE-COUNTER, then LINE-COUNTER OF R2)   D2 (R2: PAGE-COUNTER OF R1, then its own LINE-COUNTER)
      *>   GENERATE D1:  R1's PAGE-COUNTER is 1; R2 has printed nothing, its LINE-COUNTER is 0      => R1: `01 00`
      *>   GENERATE D2:  R1's PAGE-COUNTER is 1; R2's own (implicitly qualified) LINE-COUNTER is 1  => R2: `01 01`
      *>   MOVE 40 TO PAGE-COUNTER OF R1, then GENERATE D2: 40 and R2's LINE-COUNTER 2              => R2: `40 02`
      *>   GENERATE D1:  R1's PAGE-COUNTER is now 40; R2's LINE-COUNTER is 2                        => R1: `40 02`
      *> Fails (COBOL0899 'a counter of another report ... not yet implemented') on a binder that stages the
      *> qualified counter of a different report.
      *>
      *> THE READ-BACK IS BYTE-WISE: a one-character record on a second SELECT over each report file is legal at every
      *> edition (see pb565_report_repeating_entry).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1456O85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "pb1456o85a.txt".
           SELECT P2 ASSIGN TO "pb1456o85b.txt".
           SELECT C1 ASSIGN TO "pb1456o85a.txt".
           SELECT C2 ASSIGN TO "pb1456o85b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  P1 REPORT IS R1.
       FD  P2 REPORT IS R2.
       FD  C1.
       01  C1-REC PIC X.
       FD  C2.
       01  C2-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-I   PIC 99 VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       01  WS-BYTE PIC X.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 30 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE PAGE-COUNTER.
           02  COLUMN 4 PIC 99 SOURCE LINE-COUNTER OF R2.
       RD  R2 PAGE LIMIT IS 30 LINES.
       01  D2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE PAGE-COUNTER OF R1.
           02  COLUMN 4 PIC 99 SOURCE LINE-COUNTER.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT P1 P2.
           INITIATE R1 R2.
           GENERATE D1.
           GENERATE D2.
           MOVE 40 TO PAGE-COUNTER OF R1.
           GENERATE D2.
           GENERATE D1.
           TERMINATE R1 R2.
           CLOSE P1 P2.
           DISPLAY "R1".
           OPEN INPUT C1.
           PERFORM UNTIL WS-EOF = "Y"
               READ C1
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END MOVE C1-REC TO WS-BYTE PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE C1.
           PERFORM SHOW-LINE.
           DISPLAY "R2".
           MOVE "N" TO WS-EOF.
           OPEN INPUT C2.
           PERFORM UNTIL WS-EOF = "Y"
               READ C2
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END MOVE C2-REC TO WS-BYTE PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE C2.
           PERFORM SHOW-LINE.
           EXIT PROGRAM.
       TAKE-BYTE.
           IF WS-BYTE = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF WS-BYTE NOT = SYM-X0D
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM PB1456O85.
