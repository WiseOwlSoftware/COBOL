      *>--- conformance-case
      *> id: pb429_page_counter_receiving
      *> rules: [SR-8.4.3.1.3-12, SR-8.4.3.15.3-1, SR-14.9.25.3-4,
      *>    1985-SR-VI.6.19.3-1, 1985-SR-XIII.3.5.5-2,
      *>    2014-SR-8.4.2.1.2-12, 2014-SR-14.9.24.2-4,
      *>    2014-SR-8.4.2.15.2-1, 2002-SR-8.4.2.14.2-1,
      *>    2002-SR-14.8.24.2-4, SR-8.4.3.15.3-3, 2014-SR-8.4.2.15.2-3,
      *>    2002-SR-8.4.2.14.2-3, 1985-SR-XIII.3.5.5-6]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> ⛔ PAGE-COUNTER IS A LEGAL RECEIVING OPERAND, IN EVERY CONTEXT THAT ADMITS AN INTEGER DATA ITEM
      *> (kb/Work PB429). Before this, `MOVE 7 TO PAGE-COUNTER` drew COBOL0899 "PAGE-COUNTER as a
      *> receiving operand (legal) is not yet implemented" — the compiler refusing a program while conceding
      *> in its own diagnostic that the program was right.
      *>
      *> THE RULE. §2023:8.4.3.15.3 SR1: "In the report section, PAGE-COUNTER and LINE-COUNTER may be referenced
      *> only in a SOURCE clause. In the procedure division, PAGE-COUNTER and LINE-COUNTER may be referenced
      *> in any context where an integer data item may appear." SR3 then subtracts one of them, and only one:
      *> "LINE-COUNTER shall not be referenced as a receiving operand." PAGE-COUNTER is therefore admitted as
      *> a receiving operand by the explicit construction of the two rules — and §2023:13.18.37.4 GR6's
      *> parenthetical, "this phrase ensures that PAGE-COUNTER will be one, effective from the start of the
      *> next page (unless procedurally altered)", is the standard naming the very use. §2023:8.4.3.15.4 GR1 makes
      *> the counters "temporary unsigned integer data items of class and category numeric", which is the
      *> receiving profile every store below goes through. The complement is
      *> conformance:cases/8.4.3.15-Report-counters/pb429-line-counter-receiving, which pins SR3 at every edition.
      *>
      *> SR1 NAMES NO STATEMENT, so this golden runs the COUNTER THROUGH THE CONTEXTS, not through MOVE:
      *> each line below is one context that admits an integer data item, and each expected value is the
      *> arithmetic of the statement itself. INITIATE sets PAGE-COUNTER to 1 (§2023:14.9.21.4 GR1c and no page
      *> advance occurs here (one GENERATE on a 60-line page), so the counter's whole history is the program's.
      *>
      *>   MOVE 7 TO PAGE-COUNTER OF RPT1        ->    7   (§2023:14.9.25 — the qualified spelling, §2023:8.4.3.15.3 SR2)
      *>   ADD 3 TO PAGE-COUNTER                 ->   10
      *>   SUBTRACT 4 FROM PAGE-COUNTER          ->    6
      *>   MULTIPLY 2 BY PAGE-COUNTER            ->   12
      *>   DIVIDE 3 INTO PAGE-COUNTER            ->    4   (truncation, §2023:14.9.12.4 — 12 / 3 = 4 exactly)
      *>   COMPUTE PAGE-COUNTER = PAGE-COUNTER + 40 ->   44  (it is a SENDING operand in the same statement)
      *>   ADD 1 2 GIVING PAGE-COUNTER           ->    3   (a GIVING resultant)
      *>   INITIALIZE PAGE-COUNTER               ->    0   (§2023:14.9.20.4 GR6 c: the receiving operand is of
      *>                                                   category Numeric, so the sending operand is the
      *>                                                   figurative constant ZEROES)
      *>   INSPECT WT TALLYING PAGE-COUNTER FOR ALL "X" ->    2  ("AXBXC" holds two X's; §2023:14.9.22.4
      *>                                                   GR12 a: "the content of the data item
      *>                                                   referenced by identifier-2 is incremented by
      *>                                                   one for each occurrence of literal-1 matched",
      *>                                                   and it starts at 0 from the INITIALIZE above)
      *>   UNSTRING ... WITH POINTER PAGE-COUNTER ->    7  (§2023:14.9.48.4 GR13: the pointer is "incremented by
      *>                                                   one for each character examined"; it starts at 1,
      *>                                                   "AA," and "BB," are 6 characters, so it ends at 7)
      *>
      *> The report itself is incidental: it exists so the program HAS a PAGE-COUNTER (§2023:8.4.3.15.1 — "generated
      *> automatically and exist independently for each report"), and one GENERATE proves the engine still runs
      *> after the counter has been assigned.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB429PCR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb429pcr.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS RPT1.
       WORKING-STORAGE SECTION.
       01  W      PIC 9999 VALUE 0.
       01  WT     PIC X(5) VALUE "AXBXC".
       01  WS-SRC PIC X(11) VALUE "AA,BB,CC,DD".
       01  WS-A   PIC X(2).
       01  WS-B   PIC X(2).
       01  W-E PIC ZZZ9.
       REPORT SECTION.
       RD  RPT1 PAGE LIMIT 60 LINES.
       01  DETAIL-LINE TYPE IS DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE RPT1.
           GENERATE DETAIL-LINE.
           MOVE 7 TO PAGE-COUNTER OF RPT1.
           MOVE PAGE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "MOVE=" W-E.
           ADD 3 TO PAGE-COUNTER.
           MOVE PAGE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "ADD=" W-E.
           SUBTRACT 4 FROM PAGE-COUNTER.
           MOVE PAGE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "SUB=" W-E.
           MULTIPLY 2 BY PAGE-COUNTER.
           MOVE PAGE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "MUL=" W-E.
           DIVIDE 3 INTO PAGE-COUNTER.
           MOVE PAGE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "DIV=" W-E.
           COMPUTE PAGE-COUNTER = PAGE-COUNTER + 40.
           MOVE PAGE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "COMPUTE=" W-E.
           ADD 1 2 GIVING PAGE-COUNTER.
           MOVE PAGE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "GIVING=" W-E.
           INITIALIZE PAGE-COUNTER.
           MOVE PAGE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "INITIALIZE=" W-E.
           INSPECT WT TALLYING PAGE-COUNTER FOR ALL "X".
           MOVE PAGE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "TALLY=" W-E.
           MOVE 1 TO PAGE-COUNTER.
           UNSTRING WS-SRC DELIMITED BY ","
               INTO WS-A WS-B
               WITH POINTER PAGE-COUNTER.
           MOVE PAGE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "POINTER=" W-E.
           TERMINATE RPT1.
           CLOSE RPT.
           STOP RUN.
