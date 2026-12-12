      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1_1-L2_10
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.10]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1.1 SRL2.10 (COBOL Words). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2692 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe ds10_program_data:
      * the same word in two disjoint sets is refused at 85
      * (§1985:IV.4.2.2.1.1 p4: "can belong to one and only one
      * of these disjoint sets"; "must be unique").
      * CONTROL: udw_types.cob, udw_types2.cob, udw_cd.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ZQ PIC X VALUE "Z".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "NO".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1_1-L2_11
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.11]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1.1 SRL2.11 (COBOL Words). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2692 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe ds11_report_data:
      * the same word in two disjoint sets is refused at 85
      * (§1985:IV.4.2.2.1.1 p4: "can belong to one and only one
      * of these disjoint sets"; "must be unique").
      * CONTROL: udw_types.cob, udw_types2.cob, udw_cd.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS11-REPORT-DATA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DS11.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 REPORT IS ZQ.
       WORKING-STORAGE SECTION.
       01  ZQ PIC X VALUE "Z".
       REPORT SECTION.
       RD  ZQ.
       01  TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "NO".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1_1-L2_13
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.13]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1.1 SRL2.13 (COBOL Words). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2692 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe ds13_section_data:
      * the same word in two disjoint sets is refused at 85
      * (§1985:IV.4.2.2.1.1 p4: "can belong to one and only one
      * of these disjoint sets"; "must be unique").
      * CONTROL: udw_types.cob, udw_types2.cob, udw_cd.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS13-SECTION-DATA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ZQ PIC X VALUE "Z".
       PROCEDURE DIVISION.
       ZQ SECTION.
       P0.
           DISPLAY "NO".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1_1-L2_14
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.14]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1.1 SRL2.14 (COBOL Words). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2692 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe ds14_symbolic_data:
      * the same word in two disjoint sets is refused at 85
      * (§1985:IV.4.2.2.1.1 p4: "can belong to one and only one
      * of these disjoint sets"; "must be unique").
      * CONTROL: udw_types.cob, udw_types2.cob, udw_cd.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS14-SYMBOLIC-DATA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS ZQ IS 66.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ZQ PIC X VALUE "Z".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "NO".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1_1-L2_15
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.15]
      *> files: [ZQ.cpy]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1.1 SRL2.15 (COBOL Words). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2692 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe ds15_text_data:
      * the same word in two disjoint sets is refused at 85
      * (§1985:IV.4.2.2.1.1 p4: "can belong to one and only one
      * of these disjoint sets"; "must be unique").
      * CONTROL: udw_types.cob, udw_types2.cob, udw_cd.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS15-TEXT-DATA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ZQ PIC X VALUE "Z".
       PROCEDURE DIVISION.
       P0.
           COPY ZQ.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1_1-L2_2
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.2]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1.1 SRL2.2 (COBOL Words). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2692 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe ds02_cd_data:
      * the same word in two disjoint sets is refused at 85
      * (§1985:IV.4.2.2.1.1 p4: "can belong to one and only one
      * of these disjoint sets"; "must be unique").
      * CONTROL: udw_types.cob, udw_types2.cob, udw_cd.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS02-CD-DATA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ZQ PIC X VALUE "Z".
       COMMUNICATION SECTION.
       CD  ZQ FOR INPUT
           SYMBOLIC QUEUE IS Q1.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "NO".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1_1-L2_3
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.3]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1.1 SRL2.3 (COBOL Words). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2692 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe ds03_class_data:
      * the same word in two disjoint sets is refused at 85
      * (§1985:IV.4.2.2.1.1 p4: "can belong to one and only one
      * of these disjoint sets"; "must be unique").
      * CONTROL: udw_types.cob, udw_types2.cob, udw_cd.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS03-CLASS-DATA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS ZQ IS "A" THRU "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ZQ PIC X VALUE "Z".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "NO".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1_1-L2_4
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.4]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1.1 SRL2.4 (COBOL Words). A refusal: the rule
      *> forbids line 15 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2692 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe ds04_data_para:
      * the same word in two disjoint sets is refused at 85
      * (§1985:IV.4.2.2.1.1 p4: "can belong to one and only one
      * of these disjoint sets"; "must be unique").
      * CONTROL: udw_types.cob, udw_types2.cob, udw_cd.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS04-DATA-PARA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ZQ PIC X VALUE "Z".
       PROCEDURE DIVISION.
       P0.
           DISPLAY ZQ.
           STOP RUN.
       ZQ.
           DISPLAY "NO".
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1_1-L2_5
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.5]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1.1 SRL2.5 (COBOL Words). A refusal: the rule
      *> forbids line 17 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2692 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe ds05_file_data:
      * the same word in two disjoint sets is refused at 85
      * (§1985:IV.4.2.2.1.1 p4: "can belong to one and only one
      * of these disjoint sets"; "must be unique").
      * CONTROL: udw_types.cob, udw_types2.cob, udw_cd.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS05-FILE-DATA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ZQ ASSIGN TO "DS05.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  ZQ.
       01  R1 PIC X.
       WORKING-STORAGE SECTION.
       01  ZQ PIC X.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "NO".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1_1-L2_6
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.6]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1.1 SRL2.6 (COBOL Words). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2692 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe ds06_index_data:
      * the same word in two disjoint sets is refused at 85
      * (§1985:IV.4.2.2.1.1 p4: "can belong to one and only one
      * of these disjoint sets"; "must be unique").
      * CONTROL: udw_types.cob, udw_types2.cob, udw_cd.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS06-INDEX-DATA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1.
           05  E1 PIC X OCCURS 2 INDEXED BY ZQ.
       01  ZQ PIC X VALUE "Z".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "NO".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1_1-L2_8
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.8]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1.1 SRL2.8 (COBOL Words). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2692 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe ds08_mnemonic_data:
      * the same word in two disjoint sets is refused at 85
      * (§1985:IV.4.2.2.1.1 p4: "can belong to one and only one
      * of these disjoint sets"; "must be unique").
      * CONTROL: udw_types.cob, udw_types2.cob, udw_cd.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS08-MNEMONIC-DATA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS ZQ ON STATUS IS ZQ-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ZQ PIC X VALUE "Z".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "NO".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1_1-L2_9
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.9]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1.1 SRL2.9 (COBOL Words). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2692 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe ds09_para_section:
      * the same word in two disjoint sets is refused at 85
      * (§1985:IV.4.2.2.1.1 p4: "can belong to one and only one
      * of these disjoint sets"; "must be unique").
      * CONTROL: udw_types.cob, udw_types2.cob, udw_cd.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS09-PARA-SECTION.
       PROCEDURE DIVISION.
       ZQ SECTION.
       ZQ.
           DISPLAY "NO".
           STOP RUN.
