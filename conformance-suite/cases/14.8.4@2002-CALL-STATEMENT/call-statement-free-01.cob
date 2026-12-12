*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb5623-returning-omitted-formal-2002
*> rules: [2002-GR-14.8.4.3-12]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB5623 - §2002:14.8.4.3 GR12: "If a parameter for which the omitted-argument condition is true is
      *> referenced in a called program, except as an argument or in the omitted-argument condition, the
      *> EC-PROGRAM-ARG-OMITTED exception condition is set to exist." The RETURNING identifier-3 of a CALL is not an
      *> argument and not the omitted-argument condition, so a CALL ... RETURNING that names a formal parameter
      *> (whole, or a subordinate of a group formal) whose argument was omitted references it, and §2002:14.8.4.3 GR3
      *> a) identifies it "at the beginning of the execution of the CALL statement": the condition exists there,
      *> before the activated program runs. RESUME AT NEXT STATEMENT abandons the CALL, so the activated programs
      *> (Q5623G, Q5623H, and Q5623R for the level-66 RENAMES alias of the group formal, kb/Work PB5623 review R1-1) never display "RAN". The same formal as an ARGUMENT (Q5623F) is exempt and raises nothing:
      *> Q5623F sees its own formal omitted (§2002:8.8.4.1.7.3 GR1c).
      *> Why each leg can fail: with the old emission the whole-formal and the subordinate RETURNING legs each ran
      *> the activated program and N stayed 00; the second CALL of Q5623C supplies every argument, so no reference
      *> raises (N keeps the 03 of the first activation: a program that is not INITIAL keeps its storage) and the
      *> results arrive (RX=0007, G2=12 from the alias).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q5623C IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(4).
       01 RX PIC 9(4).
       01 G.
          05 G1 PIC X(2).
          05 G2 PIC 9(2).
       PROCEDURE DIVISION USING OPTIONAL X OPTIONAL RX OPTIONAL G.
       END PROGRAM Q5623C.
      >>TURN EC-PROGRAM-ARG-OMITTED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q5623M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM Q5623C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MX PIC X(4) VALUE "ABCD".
       01 MRX PIC 9(4) VALUE 0.
       01 MG.
          05 MG1 PIC X(2) VALUE "ZZ".
          05 MG2 PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
           DISPLAY "OMITTED:"
           CALL "Q5623C" AS Q5623C USING OMITTED OMITTED OMITTED
           DISPLAY "SUPPLIED:"
           CALL "Q5623C" AS Q5623C USING MX MRX MG
           DISPLAY "RX=" MRX " G2=" MG2
           STOP RUN.
       END PROGRAM Q5623M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q5623C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(2) VALUE 0.
       LINKAGE SECTION.
       01 X PIC X(4).
       01 RX PIC 9(4).
       01 G.
          05 G1 PIC X(2).
          05 G2 PIC 9(2).
       66 GR66 RENAMES G1 THRU G2.
       PROCEDURE DIVISION USING OPTIONAL X OPTIONAL RX OPTIONAL G.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-ARG-OMITTED.
       H-P.
           ADD 1 TO N
           DISPLAY "  CAUGHT " N "=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           CALL "Q5623F" USING X
           CALL "Q5623G" RETURNING RX
           CALL "Q5623H" RETURNING G2
           CALL "Q5623R" RETURNING GR66
           DISPLAY "  N=" N
           GOBACK.
       END PROGRAM Q5623C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q5623F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 FX PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL FX.
           IF FX IS OMITTED
               DISPLAY "  F-X-OMITTED"
           ELSE
               DISPLAY "  F-X=" FX
           END-IF
           GOBACK.
       END PROGRAM Q5623F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q5623G.
       DATA DIVISION.
       LINKAGE SECTION.
       01 GR PIC 9(4).
       PROCEDURE DIVISION RETURNING GR.
           MOVE 7 TO GR
           DISPLAY "  G-RAN"
           GOBACK.
       END PROGRAM Q5623G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q5623H.
       DATA DIVISION.
       LINKAGE SECTION.
       01 HR PIC 9(2).
       PROCEDURE DIVISION RETURNING HR.
           MOVE 5 TO HR
           DISPLAY "  H-RAN"
           GOBACK.
       END PROGRAM Q5623H.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q5623R.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RR PIC X(4).
       PROCEDURE DIVISION RETURNING RR.
           MOVE "AB12" TO RR
           DISPLAY "  R-RAN"
           GOBACK.
       END PROGRAM Q5623R.
*>--- test
*> id: pb5623-returning-omitted-formal-below-2002
*> rules: [2002-GR-14.8.4.3-12]
*> portable: unverified
*>---
      *> kb/Work PB5623 - the omitted argument (CALL ... USING OMITTED) and the OPTIONAL phrase of the procedure
      *> division header are COBOL-2002 introductions, so §2002:14.8.4.3 GR12's reference to an omitted formal,
      *> including the RETURNING identifier-3 of a CALL, cannot be written at COBOL-85: the program draws the
      *> omitted-arguments edition diagnostic (as pb971-arg-omitted-below-2002 does for the argument form).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q5623NG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM Q5623NS.
       PROCEDURE DIVISION.
           CALL "Q5623NS" AS Q5623NS USING OMITTED
           STOP RUN.
       END PROGRAM Q5623NG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q5623NS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RX PIC 9(4).
       PROCEDURE DIVISION USING OPTIONAL RX.
           CALL "Q5623NR" RETURNING RX
           EXIT PROGRAM.
       END PROGRAM Q5623NS.
*>--- test
*> id: pb5762-call-by-reference-subscript-below-2002
*> rules: [2002-GR-14.8.4.3-3]
*> portable: unverified
*>---
      *> kb/Work PB5762 - THE EDITION FLOOR OF §2002:14.8.4.3 GR3a's EC-BOUND-SUBSCRIPT ON A BY REFERENCE ELEMENT.
      *>   cite.py --check "§2002:14.8.4.3 GR3a" "If an exception condition exists, no program is called and execution proceeds as specified in general rule 3g" -> OK
      *> The exception conditions a CALL's evaluation can set are checked only from COBOL-2002 onward: the >>TURN directive
      *> (§2023:7.3.25) is a 2002 introduction, so at --std 85 the version-conformance pass rejects it (COBOL0900). The
      *> subscripted BY REFERENCE argument is legal COBOL-85; delete the first line and it compiles at 85. The positive
      *> half is pb5762-call-by-reference-subscript-bound-2002.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5762N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 T PIC X(4) OCCURS 3 TIMES.
       01 IX PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB5762NS" USING T(IX)
           STOP RUN.
       END PROGRAM PB5762N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5762NS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L4 PIC X(4).
       PROCEDURE DIVISION USING L4.
           GOBACK.
       END PROGRAM PB5762NS.
*>--- test
*> id: pb5762-call-by-reference-subscript-bound-2002
*> rules: [2002-GR-14.8.4.3-3]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB5762 - EC-BOUND-SUBSCRIPT AT A TABLE ELEMENT PASSED BY REFERENCE.
      *> §2002:14.8.4.3 GR3a: "If an exception condition exists, no program is called and execution proceeds as specified in
      *> general rule 3g" (cite.py --check validated), and §2002:8.4.1.2.3 GR2 (--check validated) makes a subscript greater than the
      *> highest permissible occurrence number the EC-BOUND-SUBSCRIPT condition. A table whose element is an argument
      *> BY REFERENCE with a variable subscript is held in cell storage, and a reference to any element of it locates the
      *> element by a window, not by the table accessor; the subscript's range test is owed there as at every other
      *> reference. >>TURN is COBOL-2002 (§2023:7.3.25); the refusal at 85 is pinned by pb5762-call-by-reference-subscript-below-2002.
      *>
      *> WHY EACH LEG CAN FAIL (before PB5762 the window carried no range test, so legs 1 and 2 raised nothing):
      *>   1  IX = 4 (> 3): MOVE T(IX) TO A4        -> DECL-BOUND, then "M1 END"
      *>   2  IX = 4: CALL ... USING T(IX)         -> DECL-BOUND, the callee is NOT called, then "M2 END"
      *>   3  IX = 2 (in range): the same CALL     -> the callee runs on T(2) = "BBBB", then "M3 END"
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5762A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 T PIC X(4) OCCURS 3 TIMES.
       01 IX PIC 9 VALUE 4.
       01 A4 PIC X(4) VALUE "ARG4".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-BOUND SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D-BOUND-P.
           DISPLAY "DECL-BOUND [" FUNCTION EXCEPTION-STATUS "]"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           MOVE "BBBB" TO T(2)
           MOVE T(IX) TO A4
           DISPLAY "M1 END"
           CALL "PB5762AS" USING T(IX)
           DISPLAY "M2 END"
           MOVE 2 TO IX
           CALL "PB5762AS" USING T(IX)
           DISPLAY "M3 END"
           STOP RUN.
       END PROGRAM PB5762A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5762AS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L4 PIC X(4).
       PROCEDURE DIVISION USING L4.
           DISPLAY "S RAN [" L4 "]"
           GOBACK.
       END PROGRAM PB5762AS.
*>--- test
*> id: pb5640-call-bit-refmod-data-length
*> rules: [2002-SR-14.8.4.2-6]
*> portable: unverified
*>---
      *> kb/Work PB5640. §2002:14.8.4.2 SR6 (and §2014:14.9.4.2 SR6): a bit identifier-2 passed BY REFERENCE is described such that
      *> "subscripting and reference modification in identifier-2 consist of only fixed-point numeric literals or arithmetic expressions", the
      *> leftmost position AND the length, so B8(1:L) with the data-name L is refused at 2002 and 2014 (COBOL1683). §2023:14.9.4.3 SR6 narrows
      *> the rule to "subscripting and the leftmost position in a reference modification", so the program is accepted at 2023 (pb5640-call-bit-refmod-data-length-2023), where the
      *> called program receives the eight bits (1:8) and displays them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5640D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC 9(2) VALUE 8.
       01 BG.
          05 B8 PIC 1(16) USAGE BIT VALUE B"1111111100000000".
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB5640S" USING BY REFERENCE B8(1:L)
           STOP RUN.
       END PROGRAM PB5640D.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5640S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LB PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING LB.
       MAIN.
           DISPLAY LB.
           GOBACK.
       END PROGRAM PB5640S.
