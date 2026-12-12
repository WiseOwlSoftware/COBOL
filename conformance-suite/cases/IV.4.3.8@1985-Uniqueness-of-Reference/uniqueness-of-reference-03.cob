      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb6498-reference-to-duplicated-section-name-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1]
      *>---
      *> §1985:IV.4.3.8.1 SRL2.1: "uniqueness must be established through a sequence of qualifiers which
      *> precludes any ambiguity of reference". S1 is declared as a SECTION twice, and a section-name
      *> has no qualifier that could separate the two, so PERFORM S1 and GO TO S1 each leave an
      *> ambiguous reference: refused, saying the section can only be renamed. (Either statement alone
      *> fails the leg: the refusal is per reference.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6498S.
       PROCEDURE DIVISION.
       S0 SECTION.
       P0.
           PERFORM S1.
           GO TO S1.
           STOP RUN.
       S1 SECTION.
       P2.
           DISPLAY "S1 P2".
       S1 SECTION.
       P3.
           DISPLAY "S1B P3".
      *>--- test
      *> id: pb6497-switch-condition-record-item-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1, 1985-SR-IV.4.3.8.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB6497. §1985:IV.4.2.2.1.1 (cite.py: OK) puts "condition-names, data-names, and record-names" in one
      *> disjoint set and §1985:IV.4.2.2.1.1.1 lets a condition-name be defined in SPECIAL-NAMES, so a switch's status
      *> name and a data item of that spelling are one nonunique name; §1985:IV.4.3.8.1 SRL2.1 (cite.py: OK) says
      *> uniqueness "must be established through a sequence of qualifiers", and a switch condition-name takes none.
      *> A bare IF SW-ON beside 05 SW-ON of R1 is refused (COBOL1639).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6497A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 ON STATUS IS SW-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  SW-ON       PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF SW-ON DISPLAY "ON" ELSE DISPLAY "OFF".
           STOP RUN.
      *>--- test
      *> id: pb6497-switch-condition-rerun-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1, 1985-SR-IV.4.3.8.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB6497 review R1-1. The I-O-CONTROL RERUN clause's condition-name-1 is a reference to a
      *> SPECIAL-NAMES switch condition-name like IF's. §1985:IV.4.2.2.1.1 (cite.py: OK) puts "condition-names,
      *> data-names, and record-names" in one disjoint set, and §1985:IV.4.3.8.1 SRL2.1 (cite.py: OK) says
      *> uniqueness "must be established through a sequence of qualifiers which precludes any ambiguity of
      *> reference"; a switch condition-name takes none. RERUN ... EVERY SW-ON beside 05 SW-ON of R1 is refused
      *> (COBOL1639), though the procedure division names the data item only as SW-ON OF R1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6497R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 ON STATUS IS SW-ON.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "f1.dat".
       I-O-CONTROL.
           RERUN ON SYSRR EVERY SW-ON.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  R1.
           05  SW-ON       PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY SW-ON OF R1.
           STOP RUN.
      *>--- test
      *> id: pb6498-goto-alter-paragraph-of-duplicated-section-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1, 1985-SR-IV.4.3.8.1-L2.2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.1 SRL2.1: "uniqueness must be established through a sequence of qualifiers which
      *> precludes any ambiguity of reference"; SRL2.2: "A name can be qualified even though it does not
      *> need qualification". S1 is declared twice and P2 lies in only one of them, so the reference 
      *> P2 OF S1 identifies one paragraph in GO TO, GO TO DEPENDING and ALTER (both operands).
      *>  Expected output: S1 P2, S1 P4 (DEPENDING ON 2), then the altered P5 reaches S1B P3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6498G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       S0 SECTION.
       P0.
           GO TO P2 OF S1.
       P0B.
           GO TO P3 OF S1 P4 OF S1 DEPENDING ON N.
           EXIT PROGRAM.
       P0C.
           ALTER P5 OF S1 TO PROCEED TO P3 OF S1.
           GO TO P5 OF S1.
       S1 SECTION.
       P2.
           DISPLAY "S1 P2".
           GO TO P0B.
       P4.
           DISPLAY "S1 P4".
           GO TO P0C.
       P5.
           GO TO P2.
       S1 SECTION.
       P3.
           DISPLAY "S1B P3".
           EXIT PROGRAM.
       END PROGRAM PB6498G.
      *>--- test
      *> id: pb6498-perform-paragraph-of-duplicated-section-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1, 1985-SR-IV.4.3.8.1-L2.2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.1 SRL2.1: "uniqueness must be established through a sequence of qualifiers which
      *> precludes any ambiguity of reference"; SRL2.2: "A name can be qualified even though it does not
      *> need qualification". S1 is declared twice and P2 lies in only one of them, so the reference 
      *> P2 OF S1 identifies one paragraph and PERFORM runs it (alone and as a THRU range).
      *> Expected output computed from the rule: S1 P2, S1B P3, then P2 THRU P4 of the first S1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6498P.
       PROCEDURE DIVISION.
       S0 SECTION.
       P0.
           PERFORM P2 OF S1.
           PERFORM P3 OF S1.
           PERFORM P2 OF S1 THRU P4 OF S1.
           EXIT PROGRAM.
       S1 SECTION.
       P2.
           DISPLAY "S1 P2".
       P4.
           DISPLAY "S1 P4".
       S1 SECTION.
       P3.
           DISPLAY "S1B P3".
       END PROGRAM PB6498P.
      *>--- test
      *> id: 1985-SR-IV_4_3_8_1-L2_6
      *> rules: [1985-SR-IV.4.3.8.1-L2.6]
      *>---
      *> §1985:IV.4.3.8.1 SRL2.6: "If explicitly referenced, a
      *> paragraph-name must not be duplicated within a section." P1 is
      *> declared twice in section S1 (lines 20 and 22) and PERFORM P1
      *> on line 18 references it, so the program is refused; the
      *> message names both declarations at the lines that hold the
      *> paragraph-names, not at their first statements (kb/Work
      *> PB5091).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5091DP.
       PROCEDURE DIVISION.
       S1 SECTION.
       P0.
           PERFORM P1.
           STOP RUN.
       P1.
           DISPLAY "A".
       P1.
           DISPLAY "B".
      *>--- test
      *> id: 1985-SR-IV_4_3_8_1-L2_8
      *> rules: [1985-SR-IV.4.3.8.1-L2.8]
      *> portable: unverified
      *>---
      *> §1985:IV.4.3.8.1 SRL2.8 (Uniqueness of Reference). A refusal:
      *> the rule forbids line 17 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL5997 there; a compiler that accepts
      *> it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCQUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE1 ASSIGN TO PRINTA.
           SELECT PFILE2 ASSIGN TO PRINTB.
       DATA DIVISION.
       FILE SECTION.
       FD  PFILE1 LINAGE IS 20 LINES.
       01  P1-REC PIC X(20).
       FD  PFILE2 LINAGE IS 30 LINES.
       01  P2-REC PIC X(20).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PFILE1 PFILE2.
           DISPLAY LINAGE-COUNTER.
           CLOSE PFILE1 PFILE2.
           STOP RUN.
      *>--- test
      *> id: pb5166-linage-counter-own-entries-1985
      *> rules: [1985-SR-IV.4.3.8.1-L2.8]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.1 SRL2.8: LINAGE-COUNTER is qualified only "if
      *> more than one file description entry containing a LINAGE clause
      *> has been specified in the source program". LCIN specifies one
      *> (PFILE2); the GLOBAL LINAGE file of LCOUT belongs to the
      *> containing program (§1985:X.1.3.8: each program's reference is
      *> to the object that program describes). So the unqualified
      *> reference is legal at 85 and is PFILE2's register: after OPEN
      *> OUTPUT it holds 1, displayed as the PIC 9(n) register "01".
      *> Fails if the resolver counts the container's GLOBAL file too
      *> (COBOL5997 at 85). From 2014 the visible count applies and the
      *> program is refused (pb5166-linage-counter-visible-files-2014).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5166A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE1 ASSIGN TO "PB5166A1.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  PFILE1 IS GLOBAL LINAGE IS 20 LINES.
       01  P1-REC PIC X(20).
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB5166B".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5166B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE2 ASSIGN TO "PB5166A2.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  PFILE2 LINAGE IS 30 LINES.
       01  P2-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  LINAGE-COUNTER-E PIC Z9.
       PROCEDURE DIVISION.
       IN-PARA.
           OPEN OUTPUT PFILE2.
           MOVE LINAGE-COUNTER TO LINAGE-COUNTER-E
           DISPLAY LINAGE-COUNTER-E.
           CLOSE PFILE2.
           EXIT PROGRAM.
       END PROGRAM PB5166B.
       END PROGRAM PB5166A.
      *>--- test
      *> id: pb5787-linage-counter-nearest-container-1985
      *> rules: [1985-SR-IV.4.3.8.1-L2.8]
      *> accept: [85]
      *>---
      *> The contained program P5787D has no LINAGE file of its own, and its
      *> containers P5787A and P5787B each declare a GLOBAL LINAGE file (AF, BF).
      *> §1985:IV.4.3.8.1 SRL2.8 qualifies LINAGE-COUNTER only "if more than one
      *> file description entry containing a LINAGE clause has been specified in
      *> the source program"; each GLOBAL file's counter is a global name
      *> (§1985:X.4.2.4 GR1) and a reference is to "The object in program A if
      *> the name is declared in program A" (§1985:X.1.3.8.2 GR3b.1), so
      *> P5787D's unqualified reference is the counter of the NEAREST
      *> container's file, BF (B's own reference is BF's too): BF is
      *> opened (1) and written three times, so both DISPLAYs show " 4".
      *> AF, written once, would show "02".
      *> Fails if the resolver counts every visible LINAGE file (COBOL5997).
      *> From 2014 the visible count applies (pb5787-linage-counter-nearest-container-2014).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5787A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT AF ASSIGN TO "P5787AAF.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD AF IS GLOBAL LINAGE IS 10 LINES.
       01 AR PIC X(4).
       PROCEDURE DIVISION.
       PA.
           OPEN OUTPUT AF.
           MOVE "AAAA" TO AR. WRITE AR.
           CALL "P5787B".
           CLOSE AF.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5787B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT BF ASSIGN TO "P5787BBF.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD BF IS GLOBAL LINAGE IS 20 LINES.
       01 BR PIC X(4).
       WORKING-STORAGE SECTION.
       01  LINAGE-COUNTER-E PIC Z9.
       PROCEDURE DIVISION.
       PB.
           OPEN OUTPUT BF.
           MOVE "BBBB" TO BR. WRITE BR. WRITE BR. WRITE BR.
           MOVE LINAGE-COUNTER TO LINAGE-COUNTER-E
           DISPLAY "B UNQ=" LINAGE-COUNTER-E.
           CALL "P5787D".
           CLOSE BF.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5787D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LINAGE-COUNTER-E PIC Z9.
       PROCEDURE DIVISION.
       PD.
           MOVE LINAGE-COUNTER TO LINAGE-COUNTER-E
           DISPLAY "D UNQ=" LINAGE-COUNTER-E.
           EXIT PROGRAM.
       END PROGRAM P5787D.
       END PROGRAM P5787B.
       END PROGRAM P5787A.
      *>--- test
      *> id: pb5800_line_counter_contained_report_85
      *> rules: [1985-SR-IV.4.3.8.1-L2.9]
      *> accept: [85]
      *>---
      *> kb/Work PB5800. §1985:IV.4.3.8.1 SRL2.9: LINE-COUNTER must be
      *> qualified "if more than one report description entry is
      *> specified in the source program"; the text does not say
      *> whether a contained program's report descriptions count
      *> against its container. The determination D-85-COUNTER-QUAL
      *> (docs/conformance/3/) counts per program: the report
      *> description of the contained program PB5800C1IN is not counted
      *> against PB5800C1, so the container's unqualified LINE-COUNTER
      *> refers to its one report R1 and compiles. One GENERATE of the
      *> detail LINE PLUS 1 on a fresh page leaves R1's LINE-COUNTER at
      *> 1, so the line is OUTER 01. A compiler that counted the
      *> contained report would refuse the reference and print nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5800C1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "pb5800a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  P1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W PIC 99.
       01  W-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 30 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT P1.
           INITIATE R1.
           GENERATE D1.
           MOVE LINE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "OUTER " W-E.
           CALL "PB5800C1IN".
           TERMINATE R1.
           CLOSE P1.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5800C1IN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P2 ASSIGN TO "pb5800b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  P2 REPORT IS R2.
       REPORT SECTION.
       RD  R2 PAGE LIMIT IS 30 LINES.
       01  D2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       IN-P.
           OPEN OUTPUT P2.
           INITIATE R2.
           GENERATE D2.
           TERMINATE R2.
           CLOSE P2.
           EXIT PROGRAM.
       END PROGRAM PB5800C1IN.
       END PROGRAM PB5800C1.
      *>--- test
      *> id: pb5800_line_counter_own_report_over_global_85
      *> rules: [1985-SR-IV.4.3.8.1-L2.9]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB5800. §1985:IV.4.3.8.1 SRL2.9 asks for qualification
      *> "if more than one report description entry is specified in the
      *> source program", and with a GLOBAL report "the special
      *> registers LINE-COUNTER and PAGE-COUNTER are global names"
      *> (§1985:X.4.4.4 GR1). The determination D-85-COUNTER-QUAL
      *> (docs/conformance/3/): a container's GLOBAL report is not
      *> counted against a contained program that describes a report
      *> of its own, so PB5800C2IN's unqualified LINE-COUNTER refers to
      *> its own R2 and compiles. Three GENERATEs of the detail LINE
      *> PLUS 1 leave R2's LINE-COUNTER at 3 (IN1 03); R1, generated
      *> once by the container, holds 1, read through the qualified
      *> LINE-COUNTER OF R1 (IN2 01). A compiler that counted the
      *> GLOBAL report would refuse the unqualified reference; one that
      *> resolved it to R1 would print IN1 01.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5800C2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "pb5800c.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  P1 IS GLOBAL REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W PIC 99.
       REPORT SECTION.
       RD  R1 IS GLOBAL PAGE LIMIT IS 30 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE LINE-COUNTER.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT P1.
           INITIATE R1.
           GENERATE D1.
           CALL "PB5800C2IN".
           TERMINATE R1.
           CLOSE P1.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5800C2IN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P2 ASSIGN TO "pb5800d.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  P2 REPORT IS R2.
       WORKING-STORAGE SECTION.
       01  W2 PIC 99.
       01  W2-E PIC Z9.
       REPORT SECTION.
       RD  R2 PAGE LIMIT IS 30 LINES.
       01  D2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE LINE-COUNTER.
       PROCEDURE DIVISION.
       IN-P.
           OPEN OUTPUT P2.
           INITIATE R2.
           GENERATE D2.
           GENERATE D2.
           GENERATE D2.
           MOVE LINE-COUNTER TO W2.
           MOVE W2 TO W2-E
           DISPLAY "IN1 " W2-E.
           MOVE LINE-COUNTER OF R1 TO W2.
           MOVE W2 TO W2-E
           DISPLAY "IN2 " W2-E.
           TERMINATE R2.
           CLOSE P2.
           EXIT PROGRAM.
       END PROGRAM PB5800C2IN.
       END PROGRAM PB5800C2.
      *>--- test
      *> id: 1985-SR-IV_4_3_8_1-p2
      *> rules: [1985-SR-IV.4.3.8.1-p2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.1 p2 (Uniqueness of Reference). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-05.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNIQREFC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DUP-NAME PIC X VALUE "A" GLOBAL.
       01  GRP.
           02  OTHER-NAME PIC X VALUE "B".
       PROCEDURE DIVISION.
       P1.
           DISPLAY DUP-NAME GRP.
           EXIT PROGRAM.
       END PROGRAM UNIQREFC.
