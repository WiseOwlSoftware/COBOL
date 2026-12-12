      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VII_4_3_4-18
      *> rules: [1985-GR-VII.4.3.4-18]
      *> accept: [85]
      *>---
      *> §1985:VII.4.3.4 GR18 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LBLIO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISK
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  F1-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-ST PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE "AAAAA" TO F1-REC.
           WRITE F1-REC.
           CLOSE F1.
           OPEN I-O F1.
           DISPLAY WS-ST.
           READ F1 AT END DISPLAY "EOF1".
           MOVE "BBBBB" TO F1-REC.
           REWRITE F1-REC.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "EOF2".
           DISPLAY F1-REC.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM LBLIO.
      *>--- test
      *> id: 1985-GR-VII_4_3_4-19
      *> rules: [1985-GR-VII.4.3.4-19]
      *> accept: [85]
      *>---
      *> §1985:VII.4.3.4 GR19 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MFTAPE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TF1 ASSIGN TO TAPE1
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           MULTIPLE FILE TAPE CONTAINS TF1 POSITION 1.
       DATA DIVISION.
       FILE SECTION.
       FD  TF1
           LABEL RECORDS ARE STANDARD.
       01  TF1-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TF1.
           MOVE "ALPHA" TO TF1-REC.
           WRITE TF1-REC.
           MOVE "BRAVO" TO TF1-REC.
           WRITE TF1-REC.
           CLOSE TF1.
           OPEN INPUT TF1.
           READ TF1 AT END MOVE "Y" TO WS-EOF.
           DISPLAY TF1-REC.
           READ TF1 AT END MOVE "Y" TO WS-EOF.
           DISPLAY TF1-REC.
           READ TF1 AT END MOVE "Y" TO WS-EOF.
           IF WS-EOF = "Y"
               DISPLAY "EOF".
           CLOSE TF1.
           EXIT PROGRAM.
       END PROGRAM MFTAPE.
      *>--- test
      *> id: g85_bf24_01
      *> rules: [1985-GR-VII.4.3.4-2]
      *> accept: [85]
      *>---
      *> §1985:VII.4.3.4 GR2 - "If the file connector associated with
      *> file-name is an external file connector, there is only one
      *> record area associated with the file connector for the run
      *> unit." A sequential EXTERNAL file, described in G85BF2401 and
      *> in its contained G85BF2401S under the same record-name.
      *> G85BF2401 OPENs it and MOVEs MAINMOVE01 into its record area;
      *> the contained program DISPLAYs its own record-name: ONE area,
      *> so SUB-SEES=MAINMOVE01 (fails if each program had its own
      *> area: spaces or garbage). The contained program WRITEs
      *> SUBWRITE02 and leaves SUBMOVE-03 in the area; back in the
      *> caller MAIN-SEES=SUBMOVE-03 (fails the same way), and the
      *> caller WRITEs that area. Read back: R1=SUBWRITE02,
      *> R2=SUBMOVE-03, then the at end condition (EOF). The MOVE
      *> after the contained WRITE is needed: §1985:VII.4.7.4 GR2,
      *> the released record "is no longer available in the record
      *> area".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2401.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "g85bf2401.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EF IS EXTERNAL.
       01  EF-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT EF.
           MOVE "MAINMOVE01" TO EF-REC.
           CALL "G85BF2401S".
           DISPLAY "MAIN-SEES=" EF-REC.
           WRITE EF-REC.
           CLOSE EF.
           OPEN INPUT EF.
           READ EF AT END DISPLAY "EOF-EARLY".
           DISPLAY "R1=" EF-REC.
           READ EF AT END DISPLAY "EOF-EARLY".
           DISPLAY "R2=" EF-REC.
           READ EF AT END DISPLAY "EOF".
           CLOSE EF.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2401S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "g85bf2401.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EF IS EXTERNAL.
       01  EF-REC PIC X(10).
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "SUB-SEES=" EF-REC.
           MOVE "SUBWRITE02" TO EF-REC.
           WRITE EF-REC.
           MOVE "SUBMOVE-03" TO EF-REC.
           EXIT PROGRAM.
       END PROGRAM G85BF2401S.
       END PROGRAM G85BF2401.
