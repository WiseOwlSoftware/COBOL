      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5577-validate-default-destination
      *> rules: [FMT-13.18.17.2, SR-13.18.17.3-1, SR-13.18.17.3-2, GR-13.18.17.4-1, GR-13.18.17.4-2, GR-13.18.17.4-3, GR-13.18.17.4-4, FMT-13.18.18.2, SR-13.18.18.3-1, GR-13.18.18.4-1, GR-13.18.18.4-2, GR-13.18.18.4-3, GR-13.18.18.4-4, GR-13.18.18.4-6, GR-14.9.50.4-6, GR-14.9.50.4-7]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.17 DEFAULT and §2023:13.18.18 DESTINATION
      *> (§2002:13.16.16, §2002:13.16.17), the VALIDATE
      *> statement's stage two, input distribution (§2023:14.9.50.4 GR6b).
      *> A default is established for an elementary item that is invalid
      *> on format, or of usage display or national and all spaces; for an
      *> alphanumeric group whose elementary items are all display, all
      *> spaces and none invalid on format; for a national group that is
      *> all spaces (DEFAULT GR1). The default is literal-1 or identifier-1
      *> (GR2), else the value an INITIALIZE with no REPLACING or VALUE
      *> phrase gives (GR3); DEFAULT NONE leaves every receiver unchanged
      *> (GR4, DESTINATION GR4). Otherwise the item's content is moved
      *> (DESTINATION GR2), to each identifier-1 in the order written, by
      *> the MOVE rules (GR6). The operand itself is unchanged.
      *> Line 1: IN-NUM "12A" is invalid, so its INITIALIZE default 000;
      *> IN-NAME is spaces, so "NONE", the constant-name K-NONE standing
      *> for literal-1 (§2023:13.10.3 SR2); IN-CODE "XY" is invalid, so 42;
      *> IN-SKIP is invalid with DEFAULT NONE, so OUT-SKIP keeps 77.
      *> Line 2: the operand's content is unchanged: [12AXY].
      *> Line 3: G-GRP is spaces (X and A items), its INITIALIZE default is
      *> spaces; G-NGRP holds a numeric item, so no default and its content
      *> "   5" moves; G-NONE is spaces with DEFAULT NONE, so OUT-GN keeps
      *> ".." (DEFAULT GR4: "if the data item contains all spaces", whatever
      *> its subordinates); G-TAB has 3 occurrences when stage one counts them
      *> (§2023:14.9.50.4 GR7c), and its DESTINATION writes OUT-E and then
      *> CNT: 1, the default 7 for the invalid "X", then 2, so [2][2].
      *> Line 4: the national group is spaces, so its INITIALIZE default
      *> ("  " and national zeros 00); N-X is spaces, so its default "QQ";
      *> N-NONE is spaces with DEFAULT NONE, so OUT-NONE keeps "..".
      *> Line 5: N-X "AB" and N-NONE "CD" are valid and not spaces, so
      *> their contents move.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577DD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K-NONE      CONSTANT AS "NONE".
       01 IN-REC.
          05 IN-NUM   PIC 9(3) DESTINATION IS OUT-NUM.
          05 IN-NAME  PIC X(4) DEFAULT IS K-NONE DESTINATION OUT-NAME.
          05 IN-CODE  PIC 9(2) DEFAULT 42 DESTINATION OUT-CODE.
          05 IN-SKIP  PIC 9(2) DEFAULT NONE DESTINATION OUT-SKIP.
       01 OUT-REC.
          05 OUT-NUM  PIC 9(3).
          05 OUT-NAME PIC X(4).
          05 OUT-CODE PIC 9(2).
          05 OUT-SKIP PIC 9(2) VALUE 77.
       01 CNT         PIC 9 VALUE 3.
       01 G-REC.
          05 G-GRP DESTINATION IS OUT-GRP.
             10 G-A   PIC X(2).
             10 G-B   PIC A(2).
          05 G-NGRP DEFAULT "ZZZZ" DESTINATION OUT-NGRP.
             10 G-C   PIC X(2).
             10 G-D   PIC 9(2).
          05 G-NONE DEFAULT NONE DESTINATION OUT-GN.
             10 G-F   PIC 9(2).
          05 G-TAB OCCURS 1 TO 3 DEPENDING ON CNT.
             10 G-E   PIC 9 DEFAULT IS DEF-E DESTINATION OUT-E CNT.
       01 DEF-E       PIC 9 VALUE 7.
       01 G-OUT.
          05 OUT-GRP  PIC X(4) VALUE "....".
          05 OUT-NGRP PIC X(4) VALUE "....".
          05 OUT-GN   PIC X(2) VALUE "..".
          05 OUT-E    PIC 9 VALUE 0.
       01 N-REC.
          05 N-GRP GROUP-USAGE NATIONAL DESTINATION OUT-NG.
             10 N-1   PIC N(2).
             10 N-2   PIC 9(2) USAGE NATIONAL.
          05 N-X      PIC N(2) DEFAULT N"QQ" DESTINATION OUT-NX.
          05 N-NONE   PIC X(2) DEFAULT NONE DESTINATION OUT-NONE.
       01 OUT-NG      PIC N(4) VALUE N"....".
       01 OUT-NX      PIC N(2) VALUE N"..".
       01 OUT-NONE    PIC X(2) VALUE "..".
       PROCEDURE DIVISION.
           MOVE "12A    XY" TO IN-REC
           VALIDATE IN-REC
           DISPLAY "[" OUT-NUM "][" OUT-NAME "][" OUT-CODE "]["
                   OUT-SKIP "]"
           DISPLAY "[" IN-NUM IN-CODE "]"
           MOVE SPACES TO G-GRP
           MOVE "   5" TO G-NGRP
           MOVE SPACES TO G-NONE
           MOVE "1" TO G-TAB(1)
           MOVE "X" TO G-TAB(2)
           MOVE "2" TO G-TAB(3)
           VALIDATE G-REC
           DISPLAY "[" OUT-GRP "][" OUT-NGRP "][" OUT-GN "][" OUT-E
                   "][" CNT "]"
           MOVE ALL N" " TO N-GRP
           MOVE N"  " TO N-X
           MOVE "  " TO N-NONE
           VALIDATE N-REC
           DISPLAY "[" OUT-NG "][" OUT-NX "][" OUT-NONE "]"
           MOVE N"AB" TO N-X
           MOVE "CD" TO N-NONE
           VALIDATE N-REC
           DISPLAY "[" OUT-NG "][" OUT-NX "][" OUT-NONE "]"
           GOBACK.
       END PROGRAM PB5577DD.
      *>--- test
      *> id: pb5577-destination-clause-below-2002
      *> rules: [FMT-13.18.18.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5577 - the DESTINATION clause (ISO §2023:13.18.18;
      *> ISO/IEC 1989:2002 §13.16.17) is one of the validation-clauses,
      *> the VALIDATE facility's data description syntax and a COBOL-2002
      *> introduction. COBOL-85 has no such clause, so at --std 85 the
      *> entry is refused by name, the edition diagnostic COBOL0900 naming
      *> its introduction, as the DEFAULT clause is
      *> (cases/13.18.17-DEFAULT/pb5007-default-clause-below-2002).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577DB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IN-REC.
          05 IN-A     PIC X(2) DESTINATION IS OUT-A.
       01 OUT-A       PIC X(2).
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE"
           STOP RUN.
      *>--- test
      *> id: pb5577-destination-contained-program
      *> rules: [GR-13.18.18.4-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> A contained program may validate its container's GLOBAL record
      *> (ISO §2023:13.18.27.4 GR2), and the stage two of its elements is
      *> the DESTINATION clause the container's entry wrote: A's content
      *> is moved to the container's B (§2023:13.18.18.4 GR2; kb/Work
      *> PB5577 review R1-1's sibling: the clause was not found and the
      *> move silently omitted).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577CO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R GLOBAL.
          05 A PIC 9 DESTINATION B.
       01 B PIC 9 VALUE 0 GLOBAL.
       PROCEDURE DIVISION.
           CALL "PB5577CI"
           DISPLAY "OUTER B=" B
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577CI.
       PROCEDURE DIVISION.
           MOVE 7 TO A
           VALIDATE R
           GOBACK.
       END PROGRAM PB5577CI.
       END PROGRAM PB5577CO.
      *>--- test
      *> id: pb5577-destination-contained-function
      *> rules: [GR-13.18.18.4-6, GR-13.18.27.4-2]
      *> portable: unverified
      *>---
      *> The container's GLOBAL R writes a DESTINATION clause whose
      *> subscript evaluates a function at each use.
      *> The container binds the clause's operands in its own scope for
      *> the programs it contains, but a staged function evaluation is
      *> its own; carrying it into the contained program's VALIDATE is
      *> not built, so the operand is refused by name (COBOL7363), never
      *> distributed in part (decision: kb/Work
      *> PB5577/2026-12-05-finisher-review-r2.md).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577FO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R GLOBAL.
          05 A PIC 9 DESTINATION G-OUT(FUNCTION INTEGER(2)).
       01 G-T GLOBAL.
          05 G-OUT PIC 9 OCCURS 3.
       PROCEDURE DIVISION.
           MOVE ZEROS TO G-T
           CALL "PB5577FI"
           DISPLAY "OUTER " G-T
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577FI.
       PROCEDURE DIVISION.
           MOVE 7 TO A
           VALIDATE R
           GOBACK.
       END PROGRAM PB5577FI.
       END PROGRAM PB5577FO.
      *>--- test
      *> id: pb5577-destination-contained-index
      *> rules: [GR-13.18.18.4-6, GR-13.18.27.4-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> The container's GLOBAL R writes DESTINATION G-OUT(IX), IX an
      *> index-name of a GLOBAL table (a global name, ISO
      *> §2023:8.4.6.2.2), which the container sets to 2. The contained
      *> program validates R: A ("AB") is valid, so its content moves to
      *> G-OUT(2) (§2023:13.18.18.4 GR6) through the container's index
      *> (kb/Work PB5577 review R2-1's sibling sweep).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577XO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R GLOBAL.
          05 A PIC X(2) DEFAULT "QQ" DESTINATION G-OUT(IX).
       01 G-T GLOBAL.
          05 G-OUT PIC X(2) OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
           MOVE ALL "-" TO G-T
           SET IX TO 2
           CALL "PB5577XI"
           DISPLAY "OUTER " G-T
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577XI.
       PROCEDURE DIVISION.
           MOVE "AB" TO A
           VALIDATE R
           GOBACK.
       END PROGRAM PB5577XI.
       END PROGRAM PB5577XO.
      *>--- test
      *> id: pb5577-destination-contained-hidden
      *> rules: [GR-13.18.18.4-6, GR-13.18.27.4-2, GR-8.4.6.2.1-3]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> The container's A names its own GLOBAL B in its DESTINATION
      *> clause; the contained program validates R and declares a B of
      *> its own. The clause is written in the container, so its B is
      *> the container's (ISO §2023:8.4.6.2.1 GR3a reads a reference in
      *> the element that writes it); the contained program's B, which
      *> would hide the container's in a reference written there, is not
      *> the receiver. A (7) is valid, so 7 moves to the container's B
      *> (§2023:13.18.18.4 GR6) and the contained program's B keeps 5
      *> (kb/Work PB5577 review R2-1: the clause was refused, COBOL7363).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577HO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R GLOBAL.
          05 A PIC 9 DESTINATION B.
       01 B PIC 9 VALUE 0 GLOBAL.
       PROCEDURE DIVISION.
           CALL "PB5577HI"
           DISPLAY "OUTER B=" B
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577HI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9 VALUE 5.
       PROCEDURE DIVISION.
           MOVE 7 TO A
           VALIDATE R
           DISPLAY "INNER B=" B
           GOBACK.
       END PROGRAM PB5577HI.
       END PROGRAM PB5577HO.
      *>--- test
      *> id: pb5577-destination-method-scope
      *> rules: [SR-13.18.18.3-1, GR-13.18.18.4-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> A DESTINATION clause's identifier-1 is a reference its entry's
      *> source element makes (kb/Work PB5577 review R1-1). In a method's
      *> LOCAL-STORAGE, A's DESTINATION B names the method's own B
      *> (ISO §2023:11.7.4 GR5); the object's OA, validated inside the
      *> method, distributes to the object's OB, not to the method's own
      *> OB of that spelling. VALIDATE moves each content to its
      *> identifier-1 (§2023:13.18.18.4 GR2).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB5577MC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OR1.
          05 OA PIC 9 DESTINATION OB.
       01 OB PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R.
          05 A PIC 9 DESTINATION B.
       01 B PIC 9.
       01 OB PIC 9 VALUE 5.
       PROCEDURE DIVISION.
           MOVE 7 TO A
           VALIDATE R
           MOVE 8 TO OA
           VALIDATE OR1
           DISPLAY B " " OB
           GOBACK.
       END METHOD M1.
       IDENTIFICATION DIVISION.
       METHOD-ID. M2.
       PROCEDURE DIVISION.
           DISPLAY "OBJECT OB " OB
           GOBACK.
       END METHOD M2.
       END OBJECT.
       END CLASS PB5577MC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577MD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB5577MC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB5577MC.
       PROCEDURE DIVISION.
           INVOKE PB5577MC "NEW" RETURNING O
           INVOKE O "M1"
           INVOKE O "M2"
           GOBACK.
       END PROGRAM PB5577MD.
      *>--- test
      *> id: pb5577-destination-global-subject
      *> rules: [SR-13.18.18.3-3]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.18.3 SR3 (ISO/IEC 1989:2002 §13.16.17.2 SR3): "If
      *> the subject of the entry is a global name, every data-name
      *> appearing in identifier-1 shall be a global name." G-A is global
      *> (its record is) and names L-A, which is not: COBOL9097
      *> (kb/Work PB5577).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577DG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-REC IS GLOBAL.
          05 G-A      PIC X DESTINATION L-A.
       01 L-A         PIC X.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE"
           STOP RUN.
      *>--- test
      *> id: pb5577-destination-global-subscript
      *> rules: [SR-13.18.18.3-3]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.18.3 SR3 (ISO/IEC 1989:2002 §13.16.17.2 SR3): "If
      *> the subject of the entry is a global name, every data-name
      *> appearing in identifier-1 shall be a global name." G-A is global
      *> and its identifier-1 G-OUT(L-IX) is subscripted by L-IX, which is
      *> not: COBOL9097 (kb/Work PB5577 review R1-3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577GS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-REC IS GLOBAL.
          05 G-A      PIC 9 DESTINATION G-OUT(L-IX).
       01 G-T IS GLOBAL.
          05 G-OUT    PIC 9 OCCURS 3.
       01 L-IX        PIC 9 VALUE 2.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE"
           STOP RUN.
