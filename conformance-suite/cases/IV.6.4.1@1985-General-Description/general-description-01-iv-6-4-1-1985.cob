      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IV_6_4_1_2-p2
      *> rules: [1985-GR-IV.6.4.1.2-p2, 1985-SR-IV.6.4.1-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.1.2 p2; §1985:IV.6.4.1 p1 (General Description).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-06.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-IV.6.4.1.2-p2: a section is its header and zero, one or
      * more paragraphs; it ends before the next section, at the end of
      * the Procedure Division, or (declaratives) at END DECLARATIVES.
      * Expect: D-A / D-B / E0 / S-A / S-B / L-A / SEC OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECEXT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "S06SEC.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC  PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D-A.
           DISPLAY "D-A".
       D-B.
           DISPLAY "D-B".
       END DECLARATIVES.
       MAIN-S SECTION.
       M0.
           PERFORM D.
           PERFORM EMPTY-S.
           DISPLAY "E0".
           PERFORM S.
           PERFORM LAST-S.
           DISPLAY "SEC OK".
           EXIT PROGRAM.
       EMPTY-S SECTION.
       S SECTION.
       S-A.
           DISPLAY "S-A".
       S-B.
           DISPLAY "S-B".
       LAST-S SECTION.
       L-A.
           DISPLAY "L-A".
       END PROGRAM SECEXT.
      *>--- test
      *> id: 1985-GR-IV_6_4_1_2-p3
      *> rules: [1985-GR-IV.6.4.1.2-p3]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.1.2 p3 (General Description). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-06.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-IV.6.4.1.2-p3: a paragraph is its name, a period and a
      * space, and zero, one or more sentences; it ends before the next
      * paragraph-name or section-name, at the end of the Procedure
      * Division, or (declaratives) at END DECLARATIVES. A sentence is
      * one or more statements ended by the separator period.
      * Expect: D-B / P-A1 P-A2 / S2-A / L-A / PARA OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAREXT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "S06PAR.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC  PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D-A.
           DISPLAY "D-A".
       D-B.
           DISPLAY "D-B".
       END DECLARATIVES.
       MAIN-S SECTION.
       M0.
           PERFORM D-B.
           PERFORM P-EMPTY.
           PERFORM P-A.
           PERFORM S2-A.
           PERFORM L-A.
           DISPLAY "PARA OK".
           EXIT PROGRAM.
       P-EMPTY.
       P-A.
           DISPLAY "P-A1" WITH NO ADVANCING DISPLAY " P-A2".
       S2 SECTION.
       S2-A.
           DISPLAY "S2-A".
       LAST-S SECTION.
       L-A.
           DISPLAY "L-A".
       END PROGRAM PAREXT.
      *>--- test
      *> id: 1985-GR-IV_6_4_1_2-p5
      *> rules: [1985-GR-IV.6.4.1.2-p5]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.1.2 p5 (General Description). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1639 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R02BAD.
      * 1985 IV.6.4.1.2 p5: an identifier is the words necessary
      * to make unique reference. X alone is not unique: refuse.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          02 X PIC X VALUE "1".
       01 G2.
          02 X PIC X VALUE "2".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY X.
           STOP RUN.
      *>--- test
      *> id: pb5924-declaratives-first-85
      *> rules: [1985-SR-IV.6.4.1.1-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.6.4.1.1 (cite.py: OK): "Declarative sections must be grouped at the beginning of the Procedure Division"
      *> DECLARATIVES ... END DECLARATIVES at the beginning of the Procedure Division; execution begins
      *> at the first nondeclarative statement, so the declarative never runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DCLFIRST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB5924DCL.DAT"
           ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC  PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1-P.
           DISPLAY "ERR".
       END DECLARATIVES.
       MAIN-S SECTION.
       P1.
           DISPLAY "MAIN".
           EXIT PROGRAM.
       END PROGRAM DCLFIRST.
      *>--- test
      *> id: pb5924-declaratives-not-first-85
      *> rules: [1985-SR-IV.6.4.1.1-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.6.4.1.1 (cite.py: OK): "Declarative sections must be grouped at the beginning of the Procedure Division"
      *> The DECLARATIVES portion follows a nondeclarative section; it is not at the beginning: refused.
      *> Refused with COBOL2797, which names the placement rule (kb/Work PB5924, fixed; it was refused as a
      *> reserved-word misuse, which misled).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DCLLATE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB5924DCL.DAT"
           ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC  PIC X(10).
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       P1.
           DISPLAY "MAIN".
           STOP RUN.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1-P.
           DISPLAY "ERR".
       END DECLARATIVES.
      *>--- test
      *> id: 1985-SR-IV_6_4_1_2-p1
      *> rules: [1985-SR-IV.6.4.1.2-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.1.2 p1 (General Description). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-06.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-SR-IV.6.4.1.2-p1: a procedure is a paragraph, successive
      * paragraphs, a section or successive sections; a procedure-name
      * is a paragraph-name (which may be qualified) or a section-name.
      * Expect: S1-P / S2-P / S1-P / S1-Q / S2-P / S2-Q / NAMES OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PNAMES.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       M0.
           PERFORM P OF S1.
           PERFORM P IN S2.
           PERFORM P OF S1 THRU Q OF S1.
           PERFORM S2.
           DISPLAY "NAMES OK".
           EXIT PROGRAM.
       S1 SECTION.
       P.
           DISPLAY "S1-P".
       Q.
           DISPLAY "S1-Q".
       S2 SECTION.
       P.
           DISPLAY "S2-P".
       Q.
           DISPLAY "S2-Q".
       END PROGRAM PNAMES.
      *>--- test
      *> id: pb5924-paragraph-outside-section-85
      *> rules: [1985-SR-IV.6.4.1.2-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.6.4.1.2 (cite.py: OK): "If one paragraph is in a section, all paragraphs must be in sections"
      *> P0 precedes the first section header while P1 is in section S1: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARNOSEC.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "A".
       S1 SECTION.
       P1.
           DISPLAY "B".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_6_4_1_2-p4
      *> rules: [1985-SR-IV.6.4.1.2-p4]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.1.2 p4 (General Description). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R01BAD.
      * 1985 IV.6.4.1.2 p4: a statement begins with a COBOL verb.
      * The sentence below begins with a literal: expect refusal.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           "BAD" DISPLAY.
           STOP RUN.
