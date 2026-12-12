      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-II_6_5_1-1
      *> rules: [1985-GR-II.6.5.1-1]
      *> accept: [85]
      *>---
      *> §1985:II.6.5.1 GR1 (INTRA-PROGRAM COMMUNICATION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R01ALTER.
      * 1985 II.6.5.1 (1): an ALTERed format 1 GO TO transfers
      * control (VI.6.15.4 GR1, GR2; VI.6.7).
       PROCEDURE DIVISION.
       P0.
           ALTER SW TO PROCEED TO P2.
           GO TO SW.
       SW.
           GO TO.
       P1.
           DISPLAY "ALTER-NOT-FOLLOWED".
           EXIT PROGRAM.
       P2.
           DISPLAY "ALTER-OK".
           EXIT PROGRAM.
       END PROGRAM R01ALTER.
      *>--- test
      *> id: 1985-GR-II_6_5_1-4
      *> rules: [1985-GR-II.6.5.1-4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:II.6.5.1 GR4 (INTRA-PROGRAM COMMUNICATION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R02DECL.
      * 1985 II.6.5.1 (4): a declarative procedure is activated
      * when an I-O error condition occurs (USE AFTER ERROR).
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R02NOFILE.DAT"
               FILE STATUS IS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS1 PIC XX VALUE "00".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1-P.
           DISPLAY "DECL-ACTIVATED FS=" FS1.
       END DECLARATIVES.
       M SECTION.
       M1.
           OPEN INPUT F1.
           DISPLAY "AFTER-OPEN FS=" FS1.
           EXIT PROGRAM.
       END PROGRAM R02DECL.
      *>--- test
      *> id: 1985-GR-II_6_5_1-4-use-85
      *> rules: [1985-GR-II.6.5.1-4]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.3.4 GR26: "A value is placed in the I-O status
      *> associated with file-name to indicate the condition"
      *> The declarative procedure is activated by the I-O error
      *> condition: the OPEN INPUT of an absent non-optional file
      *> ends 35, set before the USE procedure runs (§1985:VII.4.3.4
      *> GR26a, b).
      *> Sibling of the withdrawn 1985-GR-II_6_5_1-4 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R02DECLU.
      * 1985 II.6.5.1 (4): a declarative procedure is activated
      * when an I-O error condition occurs (USE AFTER ERROR).
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R02NOFILE.DAT"
               FILE STATUS IS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS1 PIC XX VALUE "00".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1-P.
           DISPLAY "DECL-ACTIVATED FS=" FS1.
           STOP RUN.
       END DECLARATIVES.
       M SECTION.
       M1.
           OPEN INPUT F1.
           DISPLAY "AFTER-OPEN FS=" FS1.
           STOP RUN.
