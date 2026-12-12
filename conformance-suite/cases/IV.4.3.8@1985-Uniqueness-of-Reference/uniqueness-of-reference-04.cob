      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-IV_4_3_8_1-p3
      *> rules: [1985-SR-IV.4.3.8.1-p3]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.1 p3 (Uniqueness of Reference). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-05.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-SR-IV.4.3.8.1-p3: the general formats for qualification.
      * Format 1 data-name and condition-name IN data-name IN file-name,
      * Format 2 paragraph-name IN section-name, Format 4
      * LINAGE-COUNTER IN file-name (two LINAGE files), IN = OF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S05QUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "s05qa.txt".
           SELECT F2 ASSIGN TO "s05qb.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 LINAGE IS 10 LINES.
       01  R1.
           05  K       PIC X.
               88  K-ON    VALUE "Y".
           05  FILLER  PIC X(9).
       FD  F2 LINAGE IS 10 LINES.
       01  R2.
           05  K       PIC X.
               88  K-ON    VALUE "Y".
           05  FILLER  PIC X(9).
       WORKING-STORAGE SECTION.
       01  LINAGE-COUNTER-E1 PIC Z9.
       01  LINAGE-COUNTER-E2 PIC Z9.
       PROCEDURE DIVISION.
       S1 SECTION.
       PX.
           OPEN OUTPUT F1 F2.
           MOVE SPACES TO R1 R2.
           MOVE "Y" TO K IN R1 IN F1.
           MOVE "N" TO K OF R2 OF F2.
           IF K-ON IN K IN R1 IN F1
           DISPLAY "F1-K-ON".
           IF NOT K-ON OF F2
           DISPLAY "F2-K-OFF".
           WRITE R1.
           WRITE R1.
           WRITE R2.
           MOVE LINAGE-COUNTER IN F1 TO LINAGE-COUNTER-E1
           DISPLAY "LC1=" LINAGE-COUNTER-E1.
           MOVE LINAGE-COUNTER OF F2 TO LINAGE-COUNTER-E2
           DISPLAY "LC2=" LINAGE-COUNTER-E2.
           CLOSE F1 F2.
           PERFORM PX IN S2.
           PERFORM PX OF S2.
           EXIT PROGRAM.
       S2 SECTION.
       PX.
           DISPLAY "S2-PX".
       END PROGRAM S05QUAL.
      *>--- test
      *> id: pb5924-condname-ambiguous-85
      *> rules: [1985-SR-IV.4.3.8.6-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.4.3.8.6 (cite.py: OK): "a condition-name must be unique or be made unique through qualification and/or subscripting"
      *> IS-ON is a condition-name of V1 and of V2; the unqualified reference is not unique: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNAMB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-A.
           05  V1  PIC 9 VALUE 1.
               88  IS-ON  VALUE 1.
       01  REC-B.
           05  V2  PIC 9 VALUE 0.
               88  IS-ON  VALUE 1.
       01  TAB.
           05  E  PIC 9 OCCURS 3 TIMES.
               88  E-ON  VALUE 1.
       PROCEDURE DIVISION.
       P1.
           IF IS-ON DISPLAY "ON".
           STOP RUN.
      *>--- test
      *> id: pb5924-condname-qualified-85
      *> rules: [1985-SR-IV.4.3.8.6-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.4.3.8.6 (cite.py: OK): "a condition-name must be unique or be made unique through qualification and/or subscripting"
      *> IS-ON made unique by qualification (conditional variable, or its record), E-ON by subscripting;
      *> each names exactly one condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNQUAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-A.
           05  V1  PIC 9 VALUE 1.
               88  IS-ON  VALUE 1.
       01  REC-B.
           05  V2  PIC 9 VALUE 0.
               88  IS-ON  VALUE 1.
       01  TAB.
           05  E  PIC 9 OCCURS 3 TIMES.
               88  E-ON  VALUE 1.
       PROCEDURE DIVISION.
       P1.
           MOVE 0 TO E (1). MOVE 1 TO E (2). MOVE 0 TO E (3).
           IF IS-ON OF V1 DISPLAY "V1 ON" ELSE DISPLAY "V1 OFF".
           IF IS-ON OF V2 DISPLAY "V2 ON" ELSE DISPLAY "V2 OFF".
           IF IS-ON IN REC-A DISPLAY "A ON" ELSE DISPLAY "A OFF".
           IF IS-ON OF V2 OF REC-B DISPLAY "B ON" ELSE DISPLAY "B OFF".
           IF E-ON (1) DISPLAY "E1 ON" ELSE DISPLAY "E1 OFF".
           IF E-ON (2) DISPLAY "E2 ON" ELSE DISPLAY "E2 OFF".
           EXIT PROGRAM.
       END PROGRAM CNQUAL.
      *>--- test
      *> id: 1985-SR-IV_4_3_8_6-p1
      *> rules: [1985-SR-IV.4.3.8.6-p1, 1985-SR-IV.4.3.8.6-p4, 1985-SR-IV.4.3.8.6-p5]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.6 p1; §1985:IV.4.3.8.6 p4; §1985:IV.4.3.8.6 p5
      *> (Uniqueness of Reference). An output test: the program must
      *> translate and run at 85 and DISPLAY exactly the lines its .out
      *> holds, the outcome the rule requires. Placed from written and
      *> run by the PB5453 reader of lineage-reads-1985/s-05.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-SR-IV.4.3.8.6-p3/p4/p5: a condition-name of a subscripted
      * conditional variable takes the same subscripting, qualified
      * and subscripted as an identifier (condition-name-1 in place of
      * data-name-1), in IF and in SET ... TO TRUE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S05CSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  E   OCCURS 2 TIMES.
               10  V   PIC X OCCURS 3 TIMES.
                   88  V-ON  VALUE "Y".
       01  G2.
           05  V       PIC X VALUE "N".
               88  V-ON  VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE ALL "N" TO G1.
           SET V-ON OF V IN E OF G1 (2 3) TO TRUE.
           SET V-ON IN G2 TO TRUE.
           IF V-ON OF G1 (2 3) DISPLAY "G1-2-3-ON".
           IF NOT V-ON IN V OF G1 (1 3) DISPLAY "G1-1-3-OFF".
           IF V-ON OF V OF G2 DISPLAY "G2-ON".
           DISPLAY "G1=" G1.
           EXIT PROGRAM.
       END PROGRAM S05CSUB.
      *>--- test
      *> id: 1985-SR-IV_4_3_8_6-p3
      *> rules: [1985-SR-IV.4.3.8.6-p3]
      *> portable: unverified
      *>---
      *> §1985:IV.4.3.8.6 p3 (Uniqueness of Reference). A refusal: the
      *> rule forbids line 14 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL2270 there; a compiler that accepts it
      *> fails. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-05.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-SR-IV.4.3.8.6-p3: refused. V requires subscripting, so its
      * condition-name V-ON requires the same subscripting (line 14).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S05CNOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  V       PIC X OCCURS 3 TIMES.
               88  V-ON  VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE ALL "N" TO G1.
           MOVE "Y" TO V (2).
           IF V-ON
               DISPLAY "ON".
           STOP RUN.
