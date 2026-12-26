      *>--- conformance-case
      *> id: w85_pb7024_global_local_names
      *> rules: [1985-GR-X.1.3.3-p1, 1985-GR-X.1.3.3-p4,
      *>    1985-GR-X.1.3.8-L5.2, 1985-GR-X.1.3.8-L5.3,
      *>    1985-GR-X.1.3.8-L5.4, 1985-GR-X.1.3.8-L5.6,
      *>    1985-SR-X.1.3.8-p5, 1985-SR-X.1.3.8-L4.1,
      *>    1985-SR-X.1.3.8-L4.2, 1985-SR-X.1.3.8-L4.5,
      *>    1985-SR-X.4.6.3-1, 1985-GR-X.4.6.4-2, 1985-GR-X.1.3.3-p6,
      *>    1985-GR-X.1.3.4-p4, 1985-GR-X.4.6.4-1, 1985-GR-VI.4.5.4-1,
      *>    1985-SR-X.1.3.8.2-p1, 1985-GR-VI.4.5.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024: the portable form of 1985-GR-X_1_3_3-p1, with
      *> nothing the implementor defines: no mnemonic-name (each one
      *> names an implementor-name, §1985:C.2 item 12), no switch, no
      *> THRU range in the CLASS clause, the SORT collated by the
      *> STANDARD-1 alphabet and the symbolic-character IN it.
      *>  - Global and local names (§1985:X.1.3.3 p1, p4; §1985:X.1.3.8
      *>    GRL5.2 data-name, GRL5.3 file-name, GRL5.4 index-name,
      *>    GRL5.6 record-name). GF is GLOBAL, so its file-name and its
      *>    record-name GREC are global; GD, GR2 and DUP are GLOBAL 01
      *>    entries of the Working-Storage Section, so GS, GT, the
      *>    condition-name GC and the index-name GX are global
      *>    (§1985:X.4.6.3 SR1: GLOBAL on 01 entries and a file
      *>    description entry). S15IN1 and S15IN2 reference them
      *>    without describing them (§1985:X.4.6.4 GR2). S15IN1's own
      *>    DUP is local: S15IN1 sees INNER, while S15IN2, contained in
      *>    S15IN1, sees the global DUP of W85GN, OUTER. S15IN1 writes
      *>    XYZ to GF and sets GX to 2; W85GN reads XYZ back and shows
      *>    GT (GX), B. W85GN's local LD is its own; each program's
      *>    SAME-P is its own paragraph.
      *>  - Configuration Section names (§1985:X.1.3.8 p5): the class-
      *>    name HEXDIG (SRL4.2), the symbolic-character STAR (SRL4.5)
      *>    and the alphabet-name ALPH (SRL4.1) are declared in W85GN
      *>    and referenced in the contained programs. "C" is HEXDIG, "G"
      *>    is not (the class lists its characters). STAR is IN ALPH,
      *>    the STANDARD-1 set, so its ordinal 43 is the asterisk
      *>    (§1985:VI.4.5.4 GR8). SORT ... COLLATING SEQUENCE IS ALPH
      *>    orders the keys Z, 1, A by STANDARD-1: 1 A Z.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85GN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPH IS STANDARD-1
           SYMBOLIC CHARACTERS STAR IS 43 IN ALPH
           CLASS HEXDIG IS "0" "1" "2" "3" "4" "5" "6" "7" "8" "9"
               "A" "B" "C" "D" "E" "F".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT GF ASSIGN TO "W85GNGF.DAT" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  GF GLOBAL.
       01  GREC.
           05  GREC-A  PIC X(3).
       WORKING-STORAGE SECTION.
       01  GD GLOBAL.
           05  GS      PIC X VALUE "Y".
               88  GC  VALUE "Y".
           05  GT      PIC X OCCURS 3 INDEXED BY GX.
       01  GR2 GLOBAL  PIC X(5) VALUE "GLOB2".
       01  DUP GLOBAL  PIC X(5) VALUE "OUTER".
       01  LD          PIC X(5) VALUE "LOCAL".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO GT (1).
           MOVE "B" TO GT (2).
           MOVE "C" TO GT (3).
           CALL "S15IN1".
           PERFORM SAME-P.
           DISPLAY "OUT-GX=" GT (GX).
           OPEN INPUT GF.
           READ GF AT END DISPLAY "OUT-EOF".
           DISPLAY "OUT-GREC=" GREC-A.
           CLOSE GF.
           DISPLAY "OUT-LD=" LD.
           STOP RUN.
       SAME-P.
           DISPLAY "OUTER-SAME-P".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15IN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DUP         PIC X(5) VALUE "INNER".
       01  W           PIC X VALUE "C".
       01  V           PIC X VALUE "G".
       01  SRC         PIC X VALUE "Q".
       PROCEDURE DIVISION.
       MAIN-P.
           IF GC DISPLAY "IN1-GC=Y" ELSE DISPLAY "IN1-GC=N".
           DISPLAY "IN1-GS=" GS " GR2=" GR2.
           DISPLAY "IN1-DUP=" DUP.
           SET GX TO 2.
           OPEN OUTPUT GF.
           MOVE "XYZ" TO GREC-A.
           WRITE GREC.
           CLOSE GF.
           IF W IS HEXDIG DISPLAY "IN1-HEX-C=YES"
               ELSE DISPLAY "IN1-HEX-C=NO".
           IF V IS HEXDIG DISPLAY "IN1-HEX-G=YES"
               ELSE DISPLAY "IN1-HEX-G=NO".
           MOVE STAR TO SRC.
           DISPLAY "IN1-STAR=" SRC.
           PERFORM SAME-P.
           CALL "S15IN2".
           EXIT PROGRAM.
       SAME-P.
           DISPLAY "INNER-SAME-P".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15IN2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "W85GNSF.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SREC.
           05  SK      PIC X.
       WORKING-STORAGE SECTION.
       01  OUTS        PIC X(3) VALUE SPACES.
       01  N           PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "IN2-DUP=" DUP.
           IF GC DISPLAY "IN2-GC=Y" ELSE DISPLAY "IN2-GC=N".
           SORT SF ON ASCENDING KEY SK
               COLLATING SEQUENCE IS ALPH
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "IN2-SORT=" OUTS.
           EXIT PROGRAM.
       IN-P.
           MOVE "Z" TO SK. RELEASE SREC.
           MOVE "1" TO SK. RELEASE SREC.
           MOVE "A" TO SK. RELEASE SREC.
       OUT-P.
           PERFORM 3 TIMES
               RETURN SF AT END DISPLAY "EOF"
               END-RETURN
               ADD 1 TO N
               MOVE SK TO OUTS (N:1)
           END-PERFORM.
       END PROGRAM S15IN2.
       END PROGRAM S15IN1.
       END PROGRAM W85GN.
