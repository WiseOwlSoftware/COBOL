      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_5_5_2
      *> rules: [1985-FMT-VI.5.5.2]
      *> accept: [85]
      *>---
      *> §1985:VI.5.5.2 (THE DATA-NAME OR FILLER CLAUSE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the witness-drafting
      *> pass (a rule the audit never drafted) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FILLER1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  WS-A            PIC X(2) VALUE "AA".
           05  FILLER          PIC X(2) VALUE "--".
           05                  PIC X(2) VALUE "BB".
           05  FILLER          PIC X    VALUE "Y".
               88  IS-YES      VALUE "Y".
           05                  PIC 9    VALUE 3.
               88  IS-THREE    VALUE 3.
           05  WS-Z            PIC X(2) VALUE "ZZ".
       01  FILLER.
           05  WS-INNER        PIC X(3) VALUE "XYZ".
           05  FILLER          PIC X(3) VALUE "123".
       01.
           05  WS-LAST         PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-REC.
           DISPLAY WS-A WS-Z.
           IF IS-YES
               DISPLAY "FILLER CONDITION TRUE"
           ELSE
               DISPLAY "FILLER CONDITION FALSE".
           IF IS-THREE
               DISPLAY "UNNAMED CONDITION TRUE"
           ELSE
               DISPLAY "UNNAMED CONDITION FALSE".
           MOVE "N4" TO WS-REC (7:2).
           IF IS-YES
               DISPLAY "FILLER CONDITION TRUE"
           ELSE
               DISPLAY "FILLER CONDITION FALSE".
           IF IS-THREE
               DISPLAY "UNNAMED CONDITION TRUE"
           ELSE
               DISPLAY "UNNAMED CONDITION FALSE".
           DISPLAY WS-INNER WS-LAST.
           EXIT PROGRAM.
       END PROGRAM FILLER1.
      *>--- test
      *> id: 1985-GR-VI_5_5_1-p1
      *> rules: [1985-GR-VI.5.5.1-p1]
      *> portable: unverified
      *>---
      *> §1985:VI.5.5.1 p1 (THE DATA-NAME OR FILLER CLAUSE). A refusal:
      *> the rule forbids line 14 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL5506 there; a compiler that accepts
      *> it fails. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-09.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-09 probe: FILLER names an item "which is not referenced
      * explicitly" (VI.5.5.1); a MOVE that names FILLER as its
      * receiver. Expect: refused. Control: s09-data.cob (FILLER items
      * declared and never named).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S09FLR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  FILLER PIC X VALUE "[".
           05  F1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       P0.
           MOVE "(" TO FILLER.
           DISPLAY REC.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VI_5_5_4-1
      *> rules: [1985-GR-VI.5.5.4-1]
      *> accept: [85]
      *>---
      *> §1985:VI.5.5.4 GR1 (THE DATA-NAME OR FILLER CLAUSE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOFILL.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  PIC X(3) VALUE "ABC".
           05  B PIC X(2) VALUE "DE".
       PROCEDURE DIVISION.
       P1.
           DISPLAY REC.
           DISPLAY B.
           EXIT PROGRAM.
       END PROGRAM NOFILL.
      *>--- test
      *> id: g85_bf09_02
      *> rules: [1985-GR-VI.5.5.4-1]
      *> accept: [85]
      *>---
      *> §1985:VI.5.5.4 GR1 - an entry with no data-name-1 or FILLER
      *> clause is treated as though FILLER had been specified.
      *>   cite.py: OK  §1985:VI.5.5.4 GR1 "the data item being
      *>     described is treated as though FILLER had been specified"
      *>   cite.py: OK  §1985:VI.6.17.4 GR3 "Index data items and
      *>     elementary FILLER data items are not affected by the
      *>     execution of an INITIALIZE statement"
      *> The CORRESPONDING phrase pairs only items "not designated by
      *> the key word FILLER" with the same data-name (§1985:VI.6.4.3
      *> GR1).
      *> DERIVATION. GRP is AB CD 12 34, the 2nd and 4th items unnamed.
      *> MOVE CORRESPONDING GRP TO GRP2 moves N1 and N2 only, so GRP2
      *> (.. .. 55 66) becomes AB..1266: the unnamed items are FILLER
      *> and correspond to nothing. INITIALIZE GRP sets N1 to spaces and
      *> N2 to zeros (§1985:VI.6.17.4 GR5) and leaves the unnamed items,
      *> FILLER, alone: "  CD0034". Fails with ABAB1234 / AB..1234-style
      *> lines if an unnamed item is paired, or with "    0000" if
      *> INITIALIZE touches it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0902.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           05  N1 PIC X(2) VALUE "AB".
           05  PIC X(2) VALUE "CD".
           05  N2 PIC 9(2) VALUE 12.
           05  PIC 9(2) VALUE 34.
       01  GRP2.
           05  N1 PIC X(2) VALUE "..".
           05  PIC X(2) VALUE "..".
           05  N2 PIC 9(2) VALUE 55.
           05  PIC 9(2) VALUE 66.
       PROCEDURE DIVISION.
       P1.
           MOVE CORRESPONDING GRP TO GRP2.
           DISPLAY GRP2.
           INITIALIZE GRP.
           DISPLAY "[" GRP "]".
           EXIT PROGRAM.
       END PROGRAM G85BF0902.
      *>--- test
      *> id: 1985-GR-VI_5_5_4-2
      *> rules: [1985-GR-VI.5.5.4-2]
      *> accept: [85]
      *>---
      *> §1985:VI.5.5.4 GR2 (THE DATA-NAME OR FILLER CLAUSE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the witness-drafting
      *> pass (a rule the audit never drafted) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FILLERCV.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05 WS-A    PIC X(3) VALUE "ABC".
           05 FILLER  PIC X    VALUE "-".
           05 FILLER  PIC X    VALUE "N".
              88 FLAG-ON    VALUE "Y".
              88 FLAG-OFF   VALUE "N".
           05 FILLER  PIC 9    VALUE 3.
              88 LOW-DIGIT  VALUE 0 THRU 4.
              88 HIGH-DIGIT VALUE 5 THRU 9.
           05 FILLER.
              88 PAIR-IS-ZZ VALUE "ZZ".
              10 WS-B    PIC X VALUE "D".
              10 FILLER  PIC X VALUE "E".
       01  FILLER     PIC X(2) VALUE "GO".
           88 SWITCH-GO   VALUE "GO".
           88 SWITCH-STOP VALUE "NO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-REC.
           IF FLAG-OFF DISPLAY "FLAG-OFF"
               ELSE DISPLAY "NOT FLAG-OFF".
           IF FLAG-ON DISPLAY "FLAG-ON"
               ELSE DISPLAY "NOT FLAG-ON".
           IF LOW-DIGIT DISPLAY "LOW-DIGIT"
               ELSE DISPLAY "NOT LOW-DIGIT".
           IF PAIR-IS-ZZ DISPLAY "PAIR-IS-ZZ"
               ELSE DISPLAY "NOT PAIR-IS-ZZ".
           IF SWITCH-GO DISPLAY "SWITCH-GO"
               ELSE DISPLAY "NOT SWITCH-GO".
           SET FLAG-ON TO TRUE.
           SET HIGH-DIGIT TO TRUE.
           SET PAIR-IS-ZZ TO TRUE.
           SET SWITCH-STOP TO TRUE.
           DISPLAY WS-REC.
           IF FLAG-OFF DISPLAY "FLAG-OFF"
               ELSE DISPLAY "NOT FLAG-OFF".
           IF FLAG-ON DISPLAY "FLAG-ON"
               ELSE DISPLAY "NOT FLAG-ON".
           IF HIGH-DIGIT DISPLAY "HIGH-DIGIT"
               ELSE DISPLAY "NOT HIGH-DIGIT".
           IF PAIR-IS-ZZ DISPLAY "PAIR-IS-ZZ"
               ELSE DISPLAY "NOT PAIR-IS-ZZ".
           IF SWITCH-GO DISPLAY "SWITCH-GO"
               ELSE DISPLAY "NOT SWITCH-GO".
           IF SWITCH-STOP DISPLAY "SWITCH-STOP"
               ELSE DISPLAY "NOT SWITCH-STOP".
           MOVE "X" TO WS-B.
           IF PAIR-IS-ZZ DISPLAY "PAIR-IS-ZZ"
               ELSE DISPLAY "NOT PAIR-IS-ZZ".
           DISPLAY WS-REC.
           EXIT PROGRAM.
       END PROGRAM FILLERCV.
