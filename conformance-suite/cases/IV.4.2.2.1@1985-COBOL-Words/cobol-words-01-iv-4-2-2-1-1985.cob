      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IV_4_2_2_1_1-1
      *> rules: [1985-GR-IV.4.2.2.1.1-1, 1985-GR-IV.4.2.2.1.1-10, 1985-GR-IV.4.2.2.1.1-11, 1985-GR-IV.4.2.2.1.1-12, 1985-GR-IV.4.2.2.1.1-13, 1985-GR-IV.4.2.2.1.1-16, 1985-GR-IV.4.2.2.1.1-17, 1985-GR-IV.4.2.2.1.1-18, 1985-GR-IV.4.2.2.1.1-3, 1985-GR-IV.4.2.2.1.1-4, 1985-GR-IV.4.2.2.1.1-5, 1985-GR-IV.4.2.2.1.1-6, 1985-GR-IV.4.2.2.1.1-7, 1985-GR-IV.4.2.2.1.1-8]
      *> accept: [85]
      *>---
      *> kb/Work PB6904 (review R1-4): the native character set is
      *> "The implementor-defined character set" (§1985:III.2 p179),
      *> and a CLASS THRU phrase names "the contiguous characters in
      *> the native character set" between its two literals
      *> (§1985:VI.4.5.4 GR10), so only those two end characters are
      *> in the class for certain and no character is outside it for
      *> certain. The class tests here read only end characters.
      *> §1985:IV.4.2.2.1.1 GR1; §1985:IV.4.2.2.1.1 GR10;
      *> §1985:IV.4.2.2.1.1 GR11; §1985:IV.4.2.2.1.1 GR12;
      *> §1985:IV.4.2.2.1.1 GR13; §1985:IV.4.2.2.1.1 GR16;
      *> §1985:IV.4.2.2.1.1 GR17; §1985:IV.4.2.2.1.1 GR18;
      *> §1985:IV.4.2.2.1.1 GR3; §1985:IV.4.2.2.1.1 GR4;
      *> §1985:IV.4.2.2.1.1 GR5; §1985:IV.4.2.2.1.1 GR6;
      *> §1985:IV.4.2.2.1.1 GR7; §1985:IV.4.2.2.1.1 GR8 (COBOL Words).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe: 1985-GR-IV.4.2.2.1.1-1..19 each type of user-
      * defined word, spelled with digits and hyphens as permitted by
      * §1985:IV.4.2.2.1.1 p1, is accepted where its format needs it.
      * kb/Work PB6844: the symbolic-character SYM-3 is observed by moving it to a
      * data item and comparing it with itself (the form a DISPLAYed symbolic
      * character takes is the implementor's, §1985:VI.4.5.4 GR8).
      * TAB-9 is set to spaces first: a data item with no VALUE clause holds no defined
      * initial value (a second compiler starts it at NUL).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UDW-TYPES-1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW-1 ON STATUS IS SW-1-ON
           ALPHABET ALPHA-2 IS NATIVE
           SYMBOLIC CHARACTERS SYM-3 IS 66
           CLASS CLS-4 IS "A" THRU "C".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FILE-5 ASSIGN TO "UDWT5.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FILE-5.
       01  REC-6                PIC X(4).
       WORKING-STORAGE SECTION.
       01  HOLD-1               PIC X.
       01  DATA-7               PIC X(4) VALUE "ACCA".
           88  COND-8           VALUE "ACCA".
       01  TAB-9.
           05  ELEM-10 PIC X OCCURS 3 TIMES INDEXED BY IDX-11.
       PROCEDURE DIVISION.
       SEC-12 SECTION.
       PARA-13.
           IF COND-8 DISPLAY "COND-8".
           IF DATA-7 IS CLS-4 DISPLAY "CLS-4".
           MOVE SYM-3 TO HOLD-1.
           IF HOLD-1 = SYM-3 DISPLAY "SYM-3".
           MOVE SPACES TO TAB-9.
           SET IDX-11 TO 2.
           MOVE "X" TO ELEM-10 (IDX-11).
           DISPLAY TAB-9.
           IF SW-1-ON DISPLAY "SW-ON" ELSE DISPLAY "SW-OFF".
           PERFORM 0014 OF 0015.
           EXIT PROGRAM.
       0015 SECTION 60.
       0014.
           DISPLAY "SEG-60".
       END PROGRAM UDW-TYPES-1.
      *>--- test
      *> id: 1985-GR-IV_4_2_2_1_1-14
      *> rules: [1985-GR-IV.4.2.2.1.1-14, 1985-GR-IV.4.2.2.1.1-19]
      *> accept: [85]
      *> files: [TXT-16.cpy]
      *>---
      *> §1985:IV.4.2.2.1.1 GR14; §1985:IV.4.2.2.1.1 GR19 (COBOL Words).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe: 1985-GR-IV.4.2.2.1.1-9,-14,-19 text-name and
      * report-name as user-defined words (§1985:IV.4.2.2.1.1 GR14,
      * GR19); library-name in udw_types3.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UDW-TYPES-2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-17 ASSIGN TO "UDWT17.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-17 REPORT IS RPT-18.
       REPORT SECTION.
       RD  RPT-18.
       01  TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(6) VALUE "RPT-18".
       PROCEDURE DIVISION.
       P0.
           COPY TXT-16.
           OPEN OUTPUT PRT-17.
           INITIATE RPT-18.
           TERMINATE RPT-18.
           CLOSE PRT-17.
           DISPLAY "RPT-OK".
           EXIT PROGRAM.
       END PROGRAM UDW-TYPES-2.
      *>--- test
      *> id: 1985-GR-IV_4_2_2_1_1-2
      *> rules: [1985-GR-IV.4.2.2.1.1-2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.1.1 GR2 (COBOL Words). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe: 1985-GR-IV.4.2.2.1.1-2 cd-name CD-21 as a
      * user-defined word (§1985:IV.4.2.2.1.1 GR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UDW-CD.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CD-21 FOR INPUT
           SYMBOLIC QUEUE IS Q-22
           MESSAGE COUNT IS CNT-23.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "CD-OK".
           EXIT PROGRAM.
       END PROGRAM UDW-CD.
      *>--- test
      *> id: 1985-GR-IV_4_2_2_1_2-1
      *> rules: [1985-GR-IV.4.2.2.1.2-1, 1985-GR-IV.4.2.2.1.2-2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.1.2 GR1; §1985:IV.4.2.2.1.2 GR2 (COBOL Words).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-IV.4.2.2.1.2-1..3: computer-name, implementor-name
      * and language-name are system-names.
      * kb/Work PB6844: the line has no UPON phrase, whose device is the implementor's
      * (§1985:VI.6.10.4 GR7); CONSOLE IS TERM stays declared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P04SYS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. MY-COMPUTER-2.
       OBJECT-COMPUTER. MY-COMPUTER-2.
       SPECIAL-NAMES.
           CONSOLE IS TERM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SYSNAMES-OK".
           EXIT PROGRAM.
       END PROGRAM P04SYS.
      *>--- test
      *> id: 1985-GR-IV_4_2_2_1_3-L2_1
      *> rules: [1985-GR-IV.4.2.2.1.3-L2.1]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1.3 GRL2.1 (COBOL Words). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0901 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-07.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 IV.4.2.2.1.3 list item 1: a required (key) word is a
      * reserved word, so MOVE as a data-name must be refused.
      * Control: rw-control.cob (MOVE-X).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWREQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MOVE             PIC X VALUE "A".
       01  THAN-X           PIC X VALUE "B".
       01  LINAGE-COUNTER-X PIC X VALUE "C".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RWCTL " THAN-X LINAGE-COUNTER-X.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-IV_4_2_2_1_3-L2_2
      *> rules: [1985-GR-IV.4.2.2.1.3-L2.2]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1.3 GRL2.2 (COBOL Words). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0901 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-07.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 IV.4.2.2.1.3 list item 2: an optional word is a
      * reserved word, so THAN as a data-name must be refused.
      * Control: rw-control.cob (THAN-X).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWOPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MOVE-X           PIC X VALUE "A".
       01  THAN             PIC X VALUE "B".
       01  LINAGE-COUNTER-X PIC X VALUE "C".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RWCTL " MOVE-X LINAGE-COUNTER-X.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-IV_4_2_2_1_3-L2_3
      *> rules: [1985-GR-IV.4.2.2.1.3-L2.3]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1.3 GRL2.3 (COBOL Words). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0901 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-07.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 IV.4.2.2.1.3 list item 3: a special purpose word
      * (special register LINAGE-COUNTER) is a reserved word, so
      * it must be refused as a data-name. Control: rw-control.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWSPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MOVE-X           PIC X VALUE "A".
       01  THAN-X           PIC X VALUE "B".
       01  LINAGE-COUNTER   PIC X VALUE "C".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RWCTL " MOVE-X THAN-X.
           STOP RUN.
      *>--- test
      *> id: pb382-class-as-data-name-at-85
      *> rules: [1985-SR-IV.4.2.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB382. §1985:IV.4.2.2.1.3: a reserved word "must not
      *> appear in the programs as user-defined words", and
      *> §1985:IV.4.2.2.1 SR1: "Reserved words form disjoint sets with
      *> user-defined words". CLASS is reserved at 85, and 1985 has no
      *> CLASS clause in a data description entry, so the entry writes
      *> CLASS as its data-name. The refusal names the word (COBOL0901),
      *> never a parse error at PIC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB382C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OK1 PIC X.
       01 CLASS PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5848-copy-text-name-add
      *> rules: [1985-SR-IV.4.2.2.1-2]
      *> files: [ADD.cpy]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1 SR1 (cite.py --check: OK): "Reserved words
      *> form disjoint sets with user-defined words"; a text-name is a
      *> user-defined word (§1985:IV.4.2.2.1.1, cite.py --check: OK),
      *> so a text-name spelled like the reserved word ADD is refused
      *> with COBOL0901 (kb/Work PB5848). SR2 (cite.py --check: OK)
      *> adds that LENGTH, RANDOM and SUM may not be used as a system-
      *> name or as a user-defined word regardless of context. The
      *> control copies a text-name that is no reserved word and prints
      *> TXT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5848A85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY ADD.
       PROCEDURE DIVISION.
       P0.
           DISPLAY TXT.
           STOP RUN.
      *>--- test
      *> id: pb5848-copy-text-name-length
      *> rules: [1985-SR-IV.4.2.2.1-2]
      *> files: [LENGTH.cpy]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1 SR1 (cite.py --check: OK): "Reserved words
      *> form disjoint sets with user-defined words"; a text-name is a
      *> user-defined word (§1985:IV.4.2.2.1.1, cite.py --check: OK),
      *> so a text-name spelled like the reserved word LENGTH is
      *> refused with COBOL0901 (kb/Work PB5848). SR2 (cite.py --check:
      *> OK) adds that LENGTH, RANDOM and SUM may not be used as a
      *> system-name or as a user-defined word regardless of context.
      *> The control copies a text-name that is no reserved word and
      *> prints TXT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5848L85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY LENGTH.
       PROCEDURE DIVISION.
       P0.
           DISPLAY TXT.
           STOP RUN.
      *>--- test
      *> id: pb5848-copy-text-name-ordinary
      *> rules: [1985-SR-IV.4.2.2.1-2]
      *> accept: [85]
      *> files: [PB5848TX.cpy]
      *>---
      *> The control of the refusals of PB5848: PB5848TX is no reserved
      *> word, so COPY PB5848TX is legal and TXT, described by the
      *> copied entry, prints.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5848C85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY PB5848TX.
       PROCEDURE DIVISION.
       P0.
           DISPLAY TXT.
           EXIT PROGRAM.
       END PROGRAM PB5848C85.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1_1-L2_1
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.1]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1.1 SRL2.1 (COBOL Words). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2692 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe ds01_alphabet_data:
      * the same word in two disjoint sets is refused at 85
      * (§1985:IV.4.2.2.1.1 p4: "can belong to one and only one
      * of these disjoint sets"; "must be unique").
      * CONTROL: udw_types.cob, udw_types2.cob, udw_cd.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS01-ALPHABET-DATA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ZQ IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ZQ PIC X VALUE "Z".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "NO".
           STOP RUN.
