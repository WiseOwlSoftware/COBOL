      *>--- conformance-case
      *> id: pb7875_control_numeric_reference_modified
      *> rules: [SR-13.18.16.3-4, GR-13.18.16.4-3, GR-13.18.16.4-4,
      *>     GR-13.18.16.4-5, SR-13.18.54.3-8, SR-13.18.57.3-10,
      *>     2002-SR-13.16.15.2-4, 2002-GR-13.16.15.3-3,
      *>     2002-GR-13.16.15.3-4, 2002-GR-13.16.15.3-5,
      *>     2002-SR-13.16.52.2-7, 2002-SR-13.16.55.2-10,
      *>     2014-SR-13.18.16.2-4, 2014-GR-13.18.16.3-3,
      *>     2014-GR-13.18.16.3-4, 2014-GR-13.18.16.3-5,
      *>     2014-SR-13.18.54.2-8, 2014-SR-13.18.57.2-10,
      *>     SR-8.4.3.3.3-1, GR-8.4.3.3.4-2, GR-8.4.3.3.4-3,
      *>     2002-SR-8.4.2.3.2-1, 2002-GR-8.4.2.3.3-2,
      *>     2002-GR-8.4.2.3.3-3, 2014-SR-8.4.2.3.2-1,
      *>     2014-GR-8.4.2.3.3-2, 2014-GR-8.4.2.3.3-3]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: it reads the report file back, and the structure
      *> of that file's records is the implementor's (§2002:13.3.4.3
      *> GR4).
      *> kb/Work PB7875. §2023:13.18.16.3 SR4 (§2002:13.16.15.2 SR4,
      *> §2014:13.18.16.2 SR4): "Data-name-1 may be
      *> reference-modified"; a reference-modified item is the
      *> characters it names (§2023:8.4.3.3.4 GR5), and a numeric item
      *> of usage display or national may be reference-modified
      *> (§2023:8.4.3.3.3 SR1). So the control is those characters: no
      *> break when only the others change (GR3, "for equality with the
      *> corresponding prior control"), and the control footings are
      *> printed with the prior characters, the current ones restored
      *> after them (GR4).
      *> V (9V9) is controlled by its first digit, S by its sign
      *> character, N (national) by its first digit. Line D prints V as
      *> it is at the GENERATE. D 2 changes other characters only: no
      *> break. D 3 changes the sign: footings N and S. D 4 changes V:
      *> all three. D 5 changes N. TERMINATE prints the three.
      *> The items keep their values after the report: 2.9 as V(1:1)
      *> and V(2:1), S -22, N 39.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7875A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb7875a.txt".
           SELECT CHK ASSIGN TO "pb7875a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  V PIC 9V9.
       01  S PIC S99 SIGN IS LEADING SEPARATE.
       01  N PIC 99 USAGE NATIONAL.
       01  K PIC 9 VALUE 1.
       01  NX PIC 99.
       REPORT SECTION.
       RD  R1 CONTROLS ARE V(1:1) S(1:1) N(1:1).
       01  DL TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
           02  COLUMN 3 PIC 9.9 SOURCE V.
       01  TYPE CF N(1:1) LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "N".
           02  COLUMN 3 PIC 9 SUM K.
           02  COLUMN 5 PIC 9 SUM K RESET ON S(1:1).
       01  TYPE CF S(1:1) LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "S".
           02  COLUMN 3 PIC 9 SUM K.
           02  COLUMN 5 PIC X SOURCE S(1:1).
       01  TYPE CF V(1:1) LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "V".
           02  COLUMN 3 PIC 9 SUM K.
           02  COLUMN 5 PIC X SOURCE V(1:1).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           MOVE 1.2 TO V.
           MOVE 11 TO S.
           MOVE 21 TO N.
           GENERATE DL.
           MOVE 1.9 TO V.
           MOVE 22 TO S.
           MOVE 29 TO N.
           GENERATE DL.
           MOVE -22 TO S.
           GENERATE DL.
           MOVE 2.9 TO V.
           GENERATE DL.
           MOVE 39 TO N.
           GENERATE DL.
           TERMINATE R1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           MOVE N TO NX.
           DISPLAY V(1:1) "." V(2:1) " " S " " NX.
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
