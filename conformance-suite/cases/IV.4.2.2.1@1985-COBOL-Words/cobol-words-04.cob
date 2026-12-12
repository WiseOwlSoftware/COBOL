      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5924-sysname-trailing-hyphen-85
      *> rules: [1985-SR-IV.4.2.2.1.2-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.4.2.2.1.2 (cite.py: OK): "each character used in the formation of a system-name"
      *> A computer-name ending in a hyphen is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYSNMH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ABC-.
       OBJECT-COMPUTER. ABC-.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: pb5924-sysname-underscore-85
      *> rules: [1985-SR-IV.4.2.2.1.2-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.4.2.2.1.2 (cite.py: OK): "each character used in the formation of a system-name"
      *> The underscore is not in the 1985 set of characters of a
      *> system-name: MY_BOX is refused at --std 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYSNMU.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. MY_BOX.
       OBJECT-COMPUTER. MY_BOX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1_2-p3
      *> rules: [1985-SR-IV.4.2.2.1.2-p3]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1.2 p3 (COBOL Words). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL7624 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-SR-IV.4.2.2.1.2-p3: the implementor-name CONSOLE used as
      * a computer-name (the three sets are disjoint).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P06DISJ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. CONSOLE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1_3-p1
      *> rules: [1985-SR-IV.4.2.2.1.3-p1]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1.3 p1 (COBOL Words). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL7654 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-SR-IV.4.2.2.1.3-p1: a reserved word must not appear as a
      * system-name (computer-name). Control: p07_resv_control.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P07RESV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. MERGE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1_4-p1
      *> rules: [1985-SR-IV.4.2.2.1.4-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.1.4 p1 (COBOL Words). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-SR-IV.4.2.2.1.4-p1: a function-name other than LENGTH,
      * RANDOM and SUM may also be a user-defined word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P12FN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MAX PIC 99 VALUE 3.
       01 UPPER-CASE PIC X(3) VALUE "abc".
       01 MEAN PIC 99 VALUE 5.
       01 R PIC 99.
       01 S PIC X(3).
       01  R-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MAX (MAX MEAN 4).
           MOVE R TO R-E
           DISPLAY "R=" R-E.
           MOVE FUNCTION UPPER-CASE (UPPER-CASE) TO S.
           DISPLAY "S=" S.
           PERFORM ORD.
           EXIT PROGRAM.
       ORD.
           DISPLAY "PARA-ORD".
       END PROGRAM P12FN.
