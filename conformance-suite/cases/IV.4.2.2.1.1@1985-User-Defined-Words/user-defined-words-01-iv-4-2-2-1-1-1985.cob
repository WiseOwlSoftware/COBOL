      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IV_4_2_2_1_1_1-p3
      *> rules: [1985-GR-IV.4.2.2.1.1.1-p3]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.1.1.1 p3 (User-Defined Words). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-IV.4.2.2.1.1.1-p3: a condition-name abbreviates the
      * relation "conditional variable = one of its values"; SET
      * condition-name TO TRUE moves its value to the variable.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P01COND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 99 VALUE 05.
          88 C-LIST VALUE 03 05 07.
          88 C-NINE VALUE 09.
       01  V-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF C-LIST DISPLAY "A=T" ELSE DISPLAY "A=F".
           IF V = 03 OR V = 05 OR V = 07
               DISPLAY "B=T" ELSE DISPLAY "B=F".
           IF C-NINE DISPLAY "C=T" ELSE DISPLAY "C=F".
           SET C-NINE TO TRUE.
           MOVE V TO V-E
           DISPLAY "V=" V-E.
           IF C-NINE DISPLAY "D=T" ELSE DISPLAY "D=F".
           SET C-LIST TO TRUE.
           MOVE V TO V-E
           DISPLAY "W=" V-E.
           EXIT PROGRAM.
       END PROGRAM P01COND.
      *>--- test
      *> id: 1985-GR-IV_4_2_2_1_1_2-p1
      *> rules: [1985-GR-IV.4.2.2.1.1.2-p1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The test DISPLAYs UPON a
      *> mnemonic-name, a hardware device the implementor defines ("The
      *> implementor will define, for each hardware device, the size of
      *> a data transfer", §1985:VI.6.10.4 GR2), not the standard
      *> display device. No portable program observes the expected
      *> lines, so the test stays out of the portable suite and WiseOwl
      *> alone runs it.
      *> §1985:IV.4.2.2.1.1.2 p1 (User-Defined Words). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-IV.4.2.2.1.1.2-p1: a mnemonic-name assigns a user word
      * to an implementor-name in SPECIAL-NAMES.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P02MNEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CONSOLE IS MY-TERMINAL
           SYSOUT IS MY-PRINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "VIA-CONSOLE" UPON MY-TERMINAL.
           DISPLAY "VIA-SYSOUT" UPON MY-PRINTER.
           EXIT PROGRAM.
       END PROGRAM P02MNEM.
      *>--- test
      *> id: pb5924-cond-name-not-a-switch-85
      *> rules: [1985-SR-IV.4.2.2.1.1.1-p2]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.4.2.2.1.1.1 (cite.py: OK): "condition-name must be assigned to the on status or off status"
      *> A SPECIAL-NAMES condition-name is assigned only to a switch's
      *> status: one on the CONSOLE device is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNDEVI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CONSOLE IS CRT ON STATUS IS CRT-ON.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NO".
           STOP RUN.
      *>--- test
      *> id: pb5924-cond-name-switch-status-85
      *> rules: [1985-SR-IV.4.2.2.1.1.1-p2]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.4.2.2.1.1.1 (cite.py: OK): "condition-name must be assigned to the on status or off status"
      *> Condition-names on a switch's on and off status (SPECIAL-NAMES)
      *> and an 88 in the Data Division are both defined and tested.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNSWIT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON OFF STATUS IS SW1-OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FLAG              PIC X VALUE "Y".
           88  FLAG-YES      VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SW1 TO OFF.
           IF SW1-OFF DISPLAY "SWITCH OFF".
           SET SW1 TO ON.
           IF SW1-ON DISPLAY "SWITCH ON".
           IF FLAG-YES DISPLAY "FLAG YES".
           EXIT PROGRAM.
       END PROGRAM CNSWIT.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1_1_3-p1
      *> rules: [1985-SR-IV.4.2.2.1.1.3-p1, 1985-SR-IV.4.2.2.1.1.4-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.1.1.3 p1; §1985:IV.4.2.2.1.1.4 p1 (User-Defined
      *> Words). An output test: the program must translate and run at
      *> 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/s-03.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-SR-IV.4.2.2.1.1.3-p1 / 1.1.4-p1: paragraph- and
      * section-names are equivalent only if the same sequence of
      * the same number of digits/characters: 1 and 01 differ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P03NAMES.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M0.
           PERFORM 1.
           PERFORM 01.
           PERFORM 2.
           PERFORM 02.
           PERFORM 007 THRU 7X.
           EXIT PROGRAM.
       1.
           DISPLAY "PARA-1".
       01.
           DISPLAY "PARA-01".
       007.
           DISPLAY "PARA-007".
       7X.
           DISPLAY "PARA-7X".
       2 SECTION.
       S2.
           DISPLAY "SECT-2".
       02 SECTION.
       S02.
           DISPLAY "SECT-02".
       END PROGRAM P03NAMES.
