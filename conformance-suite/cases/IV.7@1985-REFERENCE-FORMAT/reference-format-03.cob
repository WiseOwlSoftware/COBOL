      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-IV_7_4-p6
      *> rules: [1985-SR-IV.7.4-p6]
      *> accept: [85]
      *>---
      *> §1985:IV.7.4 p6 (REFERENCE FORMAT). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the PB5453 reader of lineage-reads-1985/s-08.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-SR-IV.7.4-p6: level-numbers 01-49, 66, 77, 88; one-digit
      * forms 1-9 equal 01-09. Expect: ABCDEFGHIJ YES
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          2 A1 PIC X VALUE "A".
          02 B1 PIC X VALUE "B".
          2 G3.
             09 G49.
                49 C1 PIC X VALUE "C".
             9 D1 PIC X VALUE "D".
          02 E1 PIC X VALUE "E".
       66 RN RENAMES A1 THRU B1.
       77 F1 PIC X VALUE "F".
          88 F-IS-F VALUE "F".
       1 H1 PIC X(4) VALUE "GHIJ".
       PROCEDURE DIVISION.
       P1.
           DISPLAY RN C1 D1 E1 F1 H1 WITH NO ADVANCING.
           IF F-IS-F DISPLAY " YES" ELSE DISPLAY " NO".
           EXIT PROGRAM.
       END PROGRAM LVLVAL.
      *>--- test
      *> id: pb5924-level-number-no-space-85
      *> rules: [1985-SR-IV.7.4-p6]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.7.4 (cite.py: OK):
      *> "At least one space must separate a level-number"
      *> 05X (no space after the level-number) is no data description entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVNS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05X PIC X VALUE "N".
       PROCEDURE DIVISION.
       P1.
           DISPLAY G.
           STOP RUN.
      *>--- test
      *> id: pb5924-level-01-area-b-85
      *> rules: [1985-SR-IV.7.4-p8]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.7.4 (cite.py: OK):
      *> "level-number 01 or 77 must begin in area A"
      *> A level-01 entry beginning in area B is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LV1B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           01 G PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
           DISPLAY G.
           STOP RUN.
      *>--- test
      *> id: pb5924-level-77-area-b-85
      *> rules: [1985-SR-IV.7.4-p8]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.7.4 (cite.py: OK):
      *> "level-number 01 or 77 must begin in area A"
      *> A level-77 entry beginning in area B is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LV7B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           77 S PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
           DISPLAY S.
           STOP RUN.
      *>--- test
      *> id: pb5924-level-number-indentation-85
      *> rules: [1985-SR-IV.7.4-p8]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.7.4 (cite.py: OK):
      *> "may begin any number of positions to the right of margin A"
      *> Level 02 entries in area A and indented into area B, 01 and 77 in
      *> area A, all compile; the record and the 77 item display ABCDE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVIL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
       02 G1 PIC X VALUE "A".
         02 G2 PIC X VALUE "B".
                             02 G3 PIC X VALUE "C".
                                                 02 G4 PIC X VALUE "D".
       77 S PIC X VALUE "E".
       PROCEDURE DIVISION.
       P1.
           DISPLAY G S.
           EXIT PROGRAM.
       END PROGRAM LVIL.
      *>--- test
      *> id: pb5924-declaratives-after-header-85
      *> rules: [1985-SR-IV.7.5-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.7.5 (cite.py: OK):
      *> "must each appear on a line by itself"
      *> DECLARATIVES on the line of the Procedure Division header is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DECL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5924D".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X.
       PROCEDURE DIVISION. DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D1-P.
           DISPLAY "ERR".
       END DECLARATIVES.
       M SECTION.
       M-P.
           DISPLAY "DECL".
           STOP RUN.
      *>--- test
      *> id: pb5924-declaratives-area-b-85
      *> rules: [1985-SR-IV.7.5-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.7.5 (cite.py: OK):
      *> "Each must begin in area A"
      *> DECLARATIVES beginning in area B is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DECL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5924D".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X.
       PROCEDURE DIVISION.
           DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D1-P.
           DISPLAY "ERR".
       END DECLARATIVES.
       M SECTION.
       M-P.
           DISPLAY "DECL".
           STOP RUN.
      *>--- test
      *> id: pb5924-declaratives-no-period-85
      *> rules: [1985-SR-IV.7.5-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.7.5 (cite.py: OK):
      *> "be followed by the separator period"
      *> DECLARATIVES without its separator period is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DECL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5924D".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D1-P.
           DISPLAY "ERR".
       END DECLARATIVES.
       M SECTION.
       M-P.
           DISPLAY "DECL".
           STOP RUN.
      *>--- test
      *> id: pb5924-declaratives-own-lines-85
      *> rules: [1985-SR-IV.7.5-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.7.5 (cite.py: OK):
      *> "must each appear on a line by itself"
      *> DECLARATIVES. and END DECLARATIVES. each alone on a line in area A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DECL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5924D".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D1-P.
           DISPLAY "ERR".
       END DECLARATIVES.
       M SECTION.
       M-P.
           DISPLAY "DECL".
           EXIT PROGRAM.
       END PROGRAM DECL.
      *>--- test
      *> id: pb5924-end-declaratives-after-sentence-85
      *> rules: [1985-SR-IV.7.5-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.7.5 (cite.py: OK):
      *> "must each appear on a line by itself"
      *> END DECLARATIVES on the line of a sentence is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DECL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5924D".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D1-P.
           DISPLAY "ERR". END DECLARATIVES.
       M SECTION.
       M-P.
           DISPLAY "DECL".
           STOP RUN.
      *>--- test
      *> id: pb5924-end-declaratives-area-b-85
      *> rules: [1985-SR-IV.7.5-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.7.5 (cite.py: OK):
      *> "Each must begin in area A"
      *> END DECLARATIVES beginning in area B is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DECL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5924D".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D1-P.
           DISPLAY "ERR".
           END DECLARATIVES.
       M SECTION.
       M-P.
           DISPLAY "DECL".
           STOP RUN.
      *>--- test
      *> id: pb5924-end-declaratives-no-period-85
      *> rules: [1985-SR-IV.7.5-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.7.5 (cite.py: OK):
      *> "be followed by the separator period"
      *> END DECLARATIVES without its separator period is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DECL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5924D".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D1-P.
           DISPLAY "ERR".
       END DECLARATIVES
       M SECTION.
       M-P.
           DISPLAY "DECL".
           STOP RUN.
