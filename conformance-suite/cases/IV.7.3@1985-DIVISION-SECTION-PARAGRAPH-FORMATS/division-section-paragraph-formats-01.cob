      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5924-division-header-area-b-85
      *> rules: [1985-SR-IV.7.3.1-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.7.3.1 (cite.py: OK):
      *> "The division header must start in area A"
      *> PROCEDURE DIVISION beginning in column 12 (area B) is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVB.
           PROCEDURE DIVISION.
       P1.
           DISPLAY "DIVB".
           STOP RUN.
      *>--- test
      *> id: pb5924-division-header-column-11-85
      *> rules: [1985-SR-IV.7.3.1-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.7.3.1 (cite.py: OK):
      *> "The division header must start in area A"
      *> PROCEDURE DIVISION beginning in column 11, the last of area A, compiles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIV11.
          PROCEDURE DIVISION.
       P1.
           DISPLAY "DIV11".
           EXIT PROGRAM.
       END PROGRAM DIV11.
      *>--- test
      *> id: pb5924-identification-header-area-b-85
      *> rules: [1985-SR-IV.7.3.1-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.7.3.1 (cite.py: OK):
      *> "The division header must start in area A"
      *> IDENTIFICATION DIVISION beginning in column 12 (area B) is refused.
           IDENTIFICATION DIVISION.
       PROGRAM-ID. IDB.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: pb5924-data-section-header-area-b-85
      *> rules: [1985-SR-IV.7.3.2-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.7.3.2 (cite.py: OK):
      *> "The section header must start in area A"
      *> WORKING-STORAGE SECTION beginning in area B is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECB.
       DATA DIVISION.
           WORKING-STORAGE SECTION.
       01 X PIC X VALUE "S".
       PROCEDURE DIVISION.
       P1.
           DISPLAY X.
           STOP RUN.
      *>--- test
      *> id: pb5924-procedure-section-header-area-b-85
      *> rules: [1985-SR-IV.7.3.2-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.7.3.2 (cite.py: OK):
      *> "The section header must start in area A"
      *> A procedure section header beginning in area B is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSECB.
       PROCEDURE DIVISION.
           S1 SECTION.
       P1.
           DISPLAY "PSECB".
           STOP RUN.
      *>--- test
      *> id: pb5924-section-header-column-10-85
      *> rules: [1985-SR-IV.7.3.2-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.7.3.2 (cite.py: OK):
      *> "The section header must start in area A"
      *> Section headers beginning in column 10 (area A) compile and run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECL.
       DATA DIVISION.
         WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "SECL".
       PROCEDURE DIVISION.
         S1 SECTION.
       P1.
           DISPLAY X.
           EXIT PROGRAM.
       END PROGRAM SECL.
      *>--- test
      *> id: 1985-SR-IV_7_3_2-p2
      *> rules: [1985-SR-IV.7.3.2-p2]
      *> accept: [85]
      *>---
      *> §1985:IV.7.3.2 p2 (DIVISION, SECTION, PARAGRAPH FORMATS). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-08.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-SR-IV.7.3.2-p2: a section holds zero, one or more
      * paragraphs (Environment, Procedure) or entries (Data).
      * Expect: S1-P1 S1-P2 X
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECCON.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "SECCONF".
       I-O-CONTROL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "X".
       LINKAGE SECTION.
       PROCEDURE DIVISION.
       S0 SECTION.
       S1 SECTION.
       S1-P1.
           DISPLAY "S1-P1 " WITH NO ADVANCING.
       S1-P2.
           DISPLAY "S1-P2 " W.
       S9 SECTION.
       S9-P1.
           EXIT PROGRAM.
       END PROGRAM SECCON.
      *>--- test
      *> id: 1985-SR-IV_7_3_3-p1
      *> rules: [1985-SR-IV.7.3.3-p1, 1985-SR-IV.7.3.3-p3]
      *> accept: [85]
      *>---
      *> §1985:IV.7.3.3 p1; §1985:IV.7.3.3 p3 (DIVISION, SECTION,
      *> PARAGRAPH FORMATS). An output test: the program must translate
      *> and run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-08.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-SR-IV.7.3.3-p1/p3: a paragraph is a paragraph-name, a
      * period and zero or more sentences, or a paragraph header and
      * entries; the first sentence or entry on the header's line or
      * in area B of the next line that is neither blank nor comment.
      * Expect: AB C D
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARFRM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. WISEOWL.
       OBJECT-COMPUTER.

      * a comment line before the entry
           WISEOWL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "A".
       PROCEDURE DIVISION.
       P0.
       P1. DISPLAY W WITH NO ADVANCING. DISPLAY "B" WITH NO ADVANCING.
       P2.

      * a comment line before the first sentence
           DISPLAY " C" WITH NO ADVANCING.
                                       DISPLAY " D".
       P3.
           EXIT PROGRAM.
       END PROGRAM PARFRM.
      *>--- test
      *> id: 1985-SR-IV_7_3_3-p2
      *> rules: [1985-SR-IV.7.3.3-p2]
      *> portable: unverified
      *>---
      *> §1985:IV.7.3.3 p2 (DIVISION, SECTION, PARAGRAPH FORMATS). A
      *> refusal: the rule forbids line 8 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL3734 there; a compiler that
      *> accepts it fails. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/s-08.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-SR-IV.7.3.3-p2 refusal: paragraph-name in area B.
      * CONTROL: t-paragraph-forms-85.cob (P2. in column 8).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARARB.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "X".
            P2.
           STOP RUN.
