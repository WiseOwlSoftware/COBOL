      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb165_repository_prototype_description_check
      *> rules: [GR-14.8.2.3.2-L2.1, GR-14.8.2.3.3-L2.1, SR-14.9.4.3-25]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB165 - a CALL whose activated program the activating
      *> element holds no signature for checks every argument against
      *> the activated program's formal parameter at run time.
      *> Each CALL names its program by LITERAL (Format 1), so the
      *> activating element holds no signature for the program it
      *> activates; the REPOSITORY paragraph still has a
      *> program-specifier for each, whose details are the program
      *> prototype definitions ahead of every unit (12.3.8.4 GR10 b);
      *> kb/Work PB2103: the specifiers used to name programs defined
      *> AFTER the paragraph with no prototype, which 12.3.8.3 SR14
      *> does not admit). A literal argument can be passed only by the
      *> program-prototype CALL (14.9.4.2 Format 2), whose details are
      *> now known when it is compiled: cases 11 and 12 are such CALLs
      *> and conform; the literal cases that do not ('ABC' and SPACE
      *> into 9(3)) are compile-time refusals and are not run here.
      *> 14.9.4.4 GR3 d): "the rules for conformance specified in
      *> 14.8.2, Parameters and 14.8.3, Returning items apply. If a
      *> violation of these rules is detected, the
      *> EC-PROGRAM-ARG-MISMATCH exception condition is set to exist if
      *> checking for it is enabled in both the activated program and
      *> activating runtime element". The element HAS a
      *> program-specifier for each program, so 14.8.2.3.2 rule 2
      *> applies BY REFERENCE: "the definition of the formal parameter
      *> and the definition of the argument shall have the same ALIGN,
      *> BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and
      *> USAGE clauses" (cases 1-3); and 14.8.2.3.3 rule 2 BY CONTENT:
      *> a numeric formal is "the same as for a COMPUTE statement"
      *> (cases 6, 7, 11, 12), any other "the same as for a MOVE
      *> statement" (cases 8, 9; Table 16: numeric noninteger to
      *> alphanumeric is "No"). 14.8.2.2 1): a group formal "shall be
      *> described with the same number or a smaller number of bytes
      *> as the corresponding argument" (cases 4, 5). A CALL by
      *> data-name reaches a program the element has a specifier for
      *> (case 14, rule 2: the COMPUTE converts) or one it has none
      *> for (case 15, rule 1: "the formal parameter shall be of the
      *> same length as the corresponding argument"). RETURNING,
      *> 14.8.3.3: "the receiving operand shall have the same ALIGN,
      *> BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and
      *> USAGE clauses" (cases 16-18). Each case prints EXC or OK.
      *> kb/Work PB2103 - 12.3.8.3 SR14: P165Q4, P165Q3, P165QX6, P165QG10, P165QG8, P165QRN, P165QRX are defined AFTER the REPOSITORY
      *> paragraph that names them, so no definition was "specified previously"; the program prototype
      *> definitions ahead of every unit (10.6.2 SR1) supply 12.3.8.4 GR10 b)'s details.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P165Q4 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
       END PROGRAM P165Q4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P165Q3 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION USING L.
       END PROGRAM P165Q3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P165QX6 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(6).
       PROCEDURE DIVISION USING L.
       END PROGRAM P165QX6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P165QG10 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 LA PIC X(5).
          05 LB PIC X(5).
       PROCEDURE DIVISION USING L.
       END PROGRAM P165QG10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P165QG8 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 LA PIC X(4).
          05 LB PIC X(4).
       PROCEDURE DIVISION USING L.
       END PROGRAM P165QG8.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P165QRN IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC 9(4).
       PROCEDURE DIVISION RETURNING LR.
       END PROGRAM P165QRN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P165QRX IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC X(4).
       PROCEDURE DIVISION RETURNING LR.
       END PROGRAM P165QRX.
       >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P165QM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P165Q4
           PROGRAM P165Q3
           PROGRAM P165QX6
           PROGRAM P165QG10
           PROGRAM P165QG8
           PROGRAM P165QRN
           PROGRAM P165QRX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A4 PIC X(4) VALUE "ABCD".
       01 N4 PIC 9(4) VALUE 1234.
       01 D2 PIC 9V9 VALUE 1.5.
       01 G8.
          05 G8A PIC X(4) VALUE "WXYZ".
          05 G8B PIC X(4) VALUE "WXYZ".
       01 G10.
          05 G10A PIC X(5) VALUE "VWXYZ".
          05 G10B PIC X(5) VALUE "VWXYZ".
       01 TGT PIC X(8).
       01 RX4 PIC X(4).
       01 RA4 PIC A(4).
       01 RN4 PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
           CALL "P165Q4" USING BY REFERENCE A4
               ON EXCEPTION DISPLAY "01 X4->94 REF EXC"
               NOT ON EXCEPTION DISPLAY "01 X4->94 REF OK"
           END-CALL
           CALL "P165Q4" USING BY REFERENCE N4
               ON EXCEPTION DISPLAY "02 94->94 REF EXC"
               NOT ON EXCEPTION DISPLAY "02 94->94 REF OK"
           END-CALL
           CALL "P165QX6" USING BY REFERENCE A4
               ON EXCEPTION DISPLAY "03 X4->X6 REF EXC"
               NOT ON EXCEPTION DISPLAY "03 X4->X6 REF OK"
           END-CALL
           CALL "P165QG10" USING BY REFERENCE G8
               ON EXCEPTION DISPLAY "04 G8->G10 REF EXC"
               NOT ON EXCEPTION DISPLAY "04 G8->G10 REF OK"
           END-CALL
           CALL "P165QG8" USING BY REFERENCE G10
               ON EXCEPTION DISPLAY "05 G10->G8 REF EXC"
               NOT ON EXCEPTION DISPLAY "05 G10->G8 REF OK"
           END-CALL
           CALL "P165Q4" USING BY CONTENT A4
               ON EXCEPTION DISPLAY "06 X4->94 CONTENT EXC"
               NOT ON EXCEPTION DISPLAY "06 X4->94 CONTENT OK"
           END-CALL
           CALL "P165Q3" USING BY CONTENT N4
               ON EXCEPTION DISPLAY "07 94->93 CONTENT EXC"
               NOT ON EXCEPTION DISPLAY "07 94->93 CONTENT OK"
           END-CALL
           CALL "P165QX6" USING BY CONTENT A4
               ON EXCEPTION DISPLAY "08 X4->X6 CONTENT EXC"
               NOT ON EXCEPTION DISPLAY "08 X4->X6 CONTENT OK"
           END-CALL
           CALL "P165QX6" USING BY CONTENT D2
               ON EXCEPTION DISPLAY "09 9V9->X6 CONTENT EXC"
               NOT ON EXCEPTION DISPLAY "09 9V9->X6 CONTENT OK"
           END-CALL
           CALL P165Q3 USING BY CONTENT 12
               ON EXCEPTION DISPLAY "11 12->93 CONTENT EXC"
               NOT ON EXCEPTION DISPLAY "11 12->93 CONTENT OK"
           END-CALL
           CALL P165Q3 USING BY CONTENT ZERO
               ON EXCEPTION DISPLAY "12 ZERO->93 CONTENT EXC"
               NOT ON EXCEPTION DISPLAY "12 ZERO->93 CONTENT OK"
           END-CALL
           MOVE "P165Q3" TO TGT
           CALL TGT USING BY CONTENT N4
               ON EXCEPTION DISPLAY "14 TGT=P165Q3 94->93 EXC"
               NOT ON EXCEPTION DISPLAY "14 TGT=P165Q3 94->93 OK"
           END-CALL
           MOVE "P165QU3" TO TGT
           CALL TGT USING BY CONTENT N4
               ON EXCEPTION DISPLAY "15 TGT=P165QU3 94->93 EXC"
               NOT ON EXCEPTION DISPLAY "15 TGT=P165QU3 94->93 OK"
           END-CALL
           CALL "P165QRN" RETURNING RX4
               ON EXCEPTION DISPLAY "16 RET 94->X4 EXC"
               NOT ON EXCEPTION DISPLAY "16 RET 94->X4 OK"
           END-CALL
           CALL "P165QRX" RETURNING RA4
               ON EXCEPTION DISPLAY "17 RET X4->A4 EXC"
               NOT ON EXCEPTION DISPLAY "17 RET X4->A4 OK"
           END-CALL
           CALL "P165QRN" RETURNING RN4
               ON EXCEPTION DISPLAY "18 RET 94->94 EXC"
               NOT ON EXCEPTION DISPLAY "18 RET 94->94 OK " RN4
           END-CALL
           STOP RUN.
       END PROGRAM P165QM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P165Q4.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "   Q4 GOT " L
           GOBACK.
       END PROGRAM P165Q4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P165Q3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION USING L.
           GOBACK.
       END PROGRAM P165Q3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P165QU3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION USING L.
           GOBACK.
       END PROGRAM P165QU3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P165QX6.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(6).
       PROCEDURE DIVISION USING L.
           DISPLAY "   QX6 GOT [" L "]"
           GOBACK.
       END PROGRAM P165QX6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P165QG10.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 LA PIC X(5).
          05 LB PIC X(5).
       PROCEDURE DIVISION USING L.
           GOBACK.
       END PROGRAM P165QG10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P165QG8.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 LA PIC X(4).
          05 LB PIC X(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "   QG8 GOT [" L "]"
           GOBACK.
       END PROGRAM P165QG8.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P165QRN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC 9(4).
       PROCEDURE DIVISION RETURNING LR.
           MOVE 42 TO LR
           GOBACK.
       END PROGRAM P165QRN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P165QRX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC X(4).
       PROCEDURE DIVISION RETURNING LR.
           MOVE "WXYZ" TO LR
           GOBACK.
       END PROGRAM P165QRX.
      *>--- test
      *> id: pb165_dynamic_call_description_check
      *> rules: [GR-14.8.2.3.2-L2.1, GR-14.8.2.3.3-L2.1, SR-14.9.4.3-25, GR-14.9.4.4-3]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB165 - the DYNAMIC Format-1 CALL checks an argument
      *> against the activated program's formal parameter.
      *> RULE (14.9.4.4 GR3 d): "the rules for conformance specified in
      *> 14.8.2, Parameters ... apply. If a violation of these rules is
      *> detected, the EC-PROGRAM-ARG-MISMATCH exception condition is
      *> set to exist if checking for it is enabled in both the
      *> activated program and activating runtime element".
      *> For a program with no program-specifier and no NESTED phrase,
      *> 14.8.2.3.2 and 14.8.2.3.3 rule 1 say "the formal parameter
      *> shall be of the same length as the corresponding argument" -
      *> BY REFERENCE and BY CONTENT alike. For an alphanumeric group
      *> BY REFERENCE, 14.8.2.2 1) says the other item shall be an
      *> alphanumeric group or an elementary alphanumeric item and "the
      *> formal parameter shall be described with the same number or a
      *> smaller number of bytes as the corresponding argument"; BY
      *> CONTENT, 14.8.2.2 2) gives the rules of a MOVE, which relate
      *> no lengths. Cases 1-9 below; each prints EXC or OK.
      *> A user-defined function and a CALL ... AS NESTED take rule 2
      *> (a conversion by MOVE or COMPUTE, not a length equality), so
      *> a longer or shorter formal is LEGAL for a BY CONTENT argument
      *> and raises nothing (cases 10 and 11).
       >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB165UF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 FARG PIC X(6).
       01 FRES PIC X(6).
       PROCEDURE DIVISION USING FARG RETURNING FRES.
           MOVE FARG TO FRES
           GOBACK.
       END FUNCTION PB165UF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165DYN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB165UF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A4 PIC X(4) VALUE "ABCD".
       01 A8 PIC X(8) VALUE "ABCDEFGH".
       01 N4 PIC 9(4) VALUE 1234.
       01 N8 PIC 9(8) VALUE 12345678.
       01 G8.
          05 G8A PIC X(4) VALUE "WXYZ".
          05 G8B PIC X(4) VALUE "WXYZ".
       01 G10.
          05 G10A PIC X(5) VALUE "VWXYZ".
          05 G10B PIC X(5) VALUE "VWXYZ".
       01 UFR PIC X(6).
       PROCEDURE DIVISION.
           CALL "PB165X6" USING BY REFERENCE A4
               ON EXCEPTION DISPLAY "1 X4->X6 REF EXC"
               NOT ON EXCEPTION DISPLAY "1 X4->X6 REF OK"
           END-CALL
           CALL "PB165N3" USING BY REFERENCE N4
               ON EXCEPTION DISPLAY "2 N4->N3 REF EXC"
               NOT ON EXCEPTION DISPLAY "2 N4->N3 REF OK"
           END-CALL
           CALL "PB165X6" USING BY CONTENT A4
               ON EXCEPTION DISPLAY "3 X4->X6 CONTENT EXC"
               NOT ON EXCEPTION DISPLAY "3 X4->X6 CONTENT OK"
           END-CALL
           CALL "PB165X4" USING BY REFERENCE A4
               ON EXCEPTION DISPLAY "4 X4->X4 REF EXC"
               NOT ON EXCEPTION DISPLAY "4 X4->X4 REF OK"
           END-CALL
           CALL "PB165G10" USING BY REFERENCE G8
               ON EXCEPTION DISPLAY "5 G8->G10 REF EXC"
               NOT ON EXCEPTION DISPLAY "5 G8->G10 REF OK"
           END-CALL
           CALL "PB165G8" USING BY REFERENCE G10
               ON EXCEPTION DISPLAY "6 G10->G8 REF EXC"
               NOT ON EXCEPTION DISPLAY "6 G10->G8 REF OK"
           END-CALL
           CALL "PB165X4" USING BY REFERENCE N4
               ON EXCEPTION DISPLAY "7 N4->X4 REF EXC"
               NOT ON EXCEPTION DISPLAY "7 N4->X4 REF OK"
           END-CALL
           CALL "PB165N3" USING BY CONTENT N4
               ON EXCEPTION DISPLAY "8 N4->N3 CONTENT EXC"
               NOT ON EXCEPTION DISPLAY "8 N4->N3 CONTENT OK"
           END-CALL
           CALL "PB165G10" USING BY CONTENT G8
               ON EXCEPTION DISPLAY "9 G8->G10 CONTENT EXC"
               NOT ON EXCEPTION DISPLAY "9 G8->G10 CONTENT OK"
           END-CALL
           MOVE FUNCTION PB165UF("ABCD") TO UFR
           DISPLAY "10 UDF X4->X6 [" UFR "]"
           CALL "PB165OUT" USING BY CONTENT N4
           CALL "PB165G8" USING BY REFERENCE N8
               ON EXCEPTION DISPLAY "12 N8->G8 REF EXC"
               NOT ON EXCEPTION DISPLAY "12 N8->G8 REF OK"
           END-CALL
           CALL "PB165G8" USING BY REFERENCE A8
               ON EXCEPTION DISPLAY "13 X8->G8 REF EXC"
               NOT ON EXCEPTION DISPLAY "13 X8->G8 REF OK"
           END-CALL
           STOP RUN.
       END PROGRAM PB165DYN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165OUT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R3 PIC 9(3).
       LINKAGE SECTION.
       01 OARG PIC 9(4).
       PROCEDURE DIVISION USING OARG.
           CALL "N3" AS NESTED USING BY CONTENT OARG
           DISPLAY "11 NESTED N4->N3 OK"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION USING L.
           GOBACK.
       END PROGRAM N3.
       END PROGRAM PB165OUT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165X6.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(6).
       PROCEDURE DIVISION USING L.
           GOBACK.
       END PROGRAM PB165X6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165X4.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
           GOBACK.
       END PROGRAM PB165X4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165N3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION USING L.
           GOBACK.
       END PROGRAM PB165N3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165G10.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 LA PIC X(5).
          05 LB PIC X(5).
       PROCEDURE DIVISION USING L.
           GOBACK.
       END PROGRAM PB165G10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165G8.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 LA PIC X(4).
          05 LB PIC X(4).
       PROCEDURE DIVISION USING L.
           GOBACK.
       END PROGRAM PB165G8.
