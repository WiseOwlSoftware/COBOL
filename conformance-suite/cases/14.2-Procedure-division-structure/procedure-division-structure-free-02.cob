*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: oo_ec_goback_raising
*> rules: [GR-14.2.3-12, GR-14.6.13.1.5-L2.2, SR-14.9.18.3-3, GR-14.9.18.4-4]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OOEC2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CERR2
           CLASS CSVC2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE OBJECT REFERENCE CSVC2.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER EXCEPTION OBJECT CERR2.
       ERR-P.
           DISPLAY "HANDLED R=" R.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE CSVC2 "NEW" RETURNING S.
           INVOKE S "WORK" RETURNING R.
           DISPLAY "AFTER-INVOKE R=" R.
           GOBACK.
       END PROGRAM OOEC2.

       IDENTIFICATION DIVISION.
       CLASS-ID. CERR2 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS CERR2.

       IDENTIFICATION DIVISION.
       CLASS-ID. CSVC2 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS CERR2.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-E USAGE OBJECT REFERENCE CERR2.
       PROCEDURE DIVISION.
       METHOD-ID. WORK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(4).
       PROCEDURE DIVISION RETURNING LK-R RAISING CERR2.
       MAIN.
           MOVE 77 TO LK-R.
           INVOKE CERR2 "NEW" RETURNING W-E.
           GOBACK RAISING W-E.
       END METHOD WORK.
       END OBJECT.
       END CLASS CSVC2.
*>--- test
*> id: pb757-invoke-omitted-not-optional
*> rules: [GR-14.2.3-3, SR-14.9.23.3-18]
*> portable: unverified
*>---
      *> kb/Work PB757 -- ISO 14.9.23.3 SR18: "If an OMITTED phrase is specified, an OPTIONAL phrase shall
      *> be specified for the corresponding formal parameter in the procedure division header."  REQ's
      *> formal X carries no OPTIONAL phrase, so the OMITTED argument is a syntax-rule violation
      *> (COBOL2237, the INVOKE twin of CALL's COBOL1685).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB757N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB757NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB757NC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PB757NC "NEW" RETURNING O.
           INVOKE O "REQ" USING OMITTED.
           STOP RUN.
       END PROGRAM PB757N1.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB757NC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. REQ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(4).
       PROCEDURE DIVISION USING X.
           DISPLAY X.
       END METHOD REQ.
       END OBJECT.
       END CLASS PB757NC.
*>--- test
*> id: pb133_omitted_args
*> rules: [GR-14.2.3-3, SR-14.9.4.3-24, GR-14.9.4.4-11, GR-14.9.4.4-12, FMT-8.8.4.8.2]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> kb/Work PB133 wave C - the OMITTED-argument facility whole (ISO 14.9.4.4 GR11, 8.8.4.8, 14.2.2
      *> OPTIONAL, 14.8.2.1 trailing omission): the written OMITTED (B-OMITTED), the TRAILING omission
      *> (C-OMITTED - two arguments against three formals, the third OPTIONAL), and the present argument's
      *> NOT OMITTED reading its value (A=0005). All three presence answers ride the ONE null-carrier law.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OM1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           CALL "S1" AS NESTED USING W-A OMITTED
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-B PIC 9(4).
       01 L-C PIC 9(4).
       PROCEDURE DIVISION USING L-A OPTIONAL L-B OPTIONAL L-C.
       P.
           IF L-B IS OMITTED DISPLAY "B-OMITTED" END-IF
           IF L-C IS OMITTED DISPLAY "C-OMITTED" END-IF
           IF L-A IS NOT OMITTED DISPLAY "A=" L-A END-IF
           GOBACK.
       END PROGRAM S1.
       END PROGRAM OM1.
*>--- test
*> id: pb133-omitted-not-optional
*> rules: [GR-14.2.3-3, SR-14.9.4.3-24, GR-14.9.4.4-12]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR24: if the OMITTED phrase is specified, the OPTIONAL phrase shall be specified for
      *> the corresponding formal parameter - checkable at BIND with the AS NESTED callee's header known
      *> (kb/Work PB133 wave C; this closes the row PB130 left PARTIAL).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OM1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           CALL "S1" AS NESTED USING W-A OMITTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-B PIC 9(4).
       01 L-C PIC 9(4).
       PROCEDURE DIVISION USING L-A L-B OPTIONAL L-C.
       P.
           IF L-B IS OMITTED DISPLAY "B-OMITTED" END-IF
           IF L-C IS OMITTED DISPLAY "C-OMITTED" END-IF
           IF L-A IS NOT OMITTED DISPLAY "A=" L-A END-IF
           GOBACK.
       END PROGRAM S1.
       END PROGRAM OM1.
*>--- test
*> id: pb992_returning_character_content
*> rules: [GR-14.2.3-8]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB992 - the CALL RETURNING channel. ISO 14.6.5 (cite.py --check 14.6.5 "the content of the data
      *> item" -> OK 14.6.5): the result of the activated program "is the content of the data item referenced by
      *> that RETURNING phrase", and 14.9.4.4 GR4 (cite.py --check 14.9.4.4 "is placed into identifier-3" -> OK
      *> 14.9.4.4 4)) places that result into identifier-3. A CONTENT transfer: the callee's PIC 9(3) returning
      *> item holds three spaces (stored through its REDEFINES), and 14.8.3.3's conforming receiver (the same
      *> PICTURE and USAGE) receives exactly those characters.
      *>
      *> DERIVED VALUES:
      *>   R=[   ]    the three spaces the callee's returning item holds.
      *>   R2=[042]   an ordinary numeric result still arrives as its digits.
      *> Before PB992 R displayed 000 - the receiver's native carrier held the value decoded from the spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB992RT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(3) VALUE 456.
       01 R2 PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
           CALL "PB992SR" RETURNING R
           DISPLAY "R=[" R "]"
           CALL "PB992NR" RETURNING R2
           DISPLAY "R2=[" R2 "]"
           GOBACK.
       END PROGRAM PB992RT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB992SR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SP PIC X(3) VALUE SPACES.
       LINKAGE SECTION.
       01 RV PIC 9(3).
       01 RVX REDEFINES RV PIC X(3).
       PROCEDURE DIVISION RETURNING RV.
           MOVE SP TO RVX
           GOBACK.
       END PROGRAM PB992SR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB992NR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 NV PIC 9(3).
       PROCEDURE DIVISION RETURNING NV.
           MOVE 42 TO NV
           GOBACK.
       END PROGRAM PB992NR.
*>--- test
*> id: w67q_pb1064_invoke_character_channel
*> rules: [GR-14.2.3-8]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1064 - the INVOKE lane of the PB992 character channel.
      *> ISO §2023:14.2.3 GR8: "If the argument is passed by reference, the
      *> activated runtime element operates as if the formal parameter
      *> occupies the same storage area as the argument." A method is an
      *> activated runtime element (§2023:14.9.23.4 GR7e -> §2023:14.2.3), so the
      *> CHARACTERS a method leaves in a BY REFERENCE formal are the
      *> argument's characters. §2023:14.9.25.4 GR4: a group moved to an
      *> elementary item "is treated exactly as if it were an alphanumeric
      *> to alphanumeric elementary move, except that there is no
      *> conversion" - so a group of spaces moved to a PIC 9(3) formal
      *> leaves three spaces, and the caller's N shows them: [   ], never
      *> a converted [000]. The same holds for a signed item (12AB), for
      *> characters that travel INTO the method (ABC, displayed there and
      *> back), for the RETURNING content (§2023:14.9.23.4 GR8 places the
      *> result into identifier-4, and §2023:14.6.5 makes the result "the
      *> content of the data item" the RETURNING phrase names: XYZ), for a
      *> universal receiver (§2023:14.9.23.3 SR6, BY REFERENCE implied) and for
      *> a packed-decimal formal, whose storage takes the group's bytes
      *> X"123C" - the packed representation of +123.
       IDENTIFICATION DIVISION.
       CLASS-ID. W67QCC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 G.
          05 GX PIC X(3) VALUE SPACES.
       LINKAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION USING BY REFERENCE L.
           MOVE G TO L
           GOBACK.
       END METHOD M.
       METHOD-ID. S.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 G.
          05 GX PIC X(4) VALUE "12AB".
       LINKAGE SECTION.
       01 L PIC S9(4).
       PROCEDURE DIVISION USING BY REFERENCE L.
           MOVE G TO L
           GOBACK.
       END METHOD S.
       METHOD-ID. P.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION USING BY REFERENCE L.
           DISPLAY "IN-P [" L "]"
           GOBACK.
       END METHOD P.
       METHOD-ID. R.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 G.
          05 GX PIC X(3) VALUE "XYZ".
       LINKAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION RETURNING L.
           MOVE G TO L
           GOBACK.
       END METHOD R.
       METHOD-ID. K.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 G.
          05 GX PIC X(2) VALUE X"123C".
       LINKAGE SECTION.
       01 L PIC S9(3) COMP-3.
       PROCEDURE DIVISION USING BY REFERENCE L.
           MOVE G TO L
           GOBACK.
       END METHOD K.
       END OBJECT.
       END CLASS W67QCC.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. W67QCM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W67QCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O  USAGE OBJECT REFERENCE W67QCC.
       01 U  USAGE OBJECT REFERENCE.
       01 N  PIC 9(3) VALUE 5.
       01 SN PIC S9(4) VALUE 7.
       01 H.
          05 HX PIC X(3) VALUE "ABC".
       01 N2 PIC 9(3) VALUE 1.
       01 N3 PIC 9(3) VALUE 2.
       01 N4 PIC 9(3) VALUE 3.
       01 KP PIC S9(3) COMP-3 VALUE 9.
       PROCEDURE DIVISION.
           INVOKE W67QCC "NEW" RETURNING O
           INVOKE O "M" USING BY REFERENCE N
           DISPLAY "N=[" N "]"
           INVOKE O "S" USING BY REFERENCE SN
           DISPLAY "SN=[" SN "]"
           MOVE H TO N2
           INVOKE O "P" USING BY REFERENCE N2
           DISPLAY "N2=[" N2 "]"
           INVOKE O "R" RETURNING N3
           DISPLAY "N3=[" N3 "]"
           SET U TO O
           INVOKE U "M" USING N4
           DISPLAY "N4=[" N4 "]"
           INVOKE O "K" USING BY REFERENCE KP
           DISPLAY "KP=[" KP "]"
           GOBACK.
       END PROGRAM W67QCM.
*>--- test
*> id: pb2690_fixed_group_vlg_element_tables_call
*> rules: [GR-14.2.3-8, SR-14.8.2.2-2]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB2690 - A FIXED-LENGTH GROUP OPPOSITE A DYNAMIC-CAPACITY TABLE
      *> OF VARIABLE-LENGTH ELEMENTS, ACROSS A FORMAT-2 CALL BOUNDARY, IN BOTH
      *> DIRECTIONS AND AS A RETURNING ITEM.
      *>
      *> 14.8.2.2 2): "If either the formal parameter or the argument is a
      *> variable length group, the formal parameter and the argument shall be
      *> compatible, as described in 8.5.1.12" (14.8.3.2 says the same of the
      *> RETURNING pair), and 8.5.1.12.1 admits a fixed-length group on the
      *> other side. FA holds a fixed table
      *> TF of two elements, each a one-character DF and a fixed table FI of two
      *> characters; L and VG hold a dynamic-capacity table whose element is a
      *> one-character item and a dynamic-capacity table. The elements
      *> correspond (8.5.1.12.3 sentence 2, the byte lengths both 3) and a fixed
      *> table is treated as a dynamic-capacity table of its fixed occurrence
      *> count (sentence 3); 14.6.9.2 moves correspondingly numbered elements
      *> by the rules of the MOVE statement, "if the sending table has a higher
      *> current capacity than the receiving table, superfluous elements are not
      *> moved" and a missing element is space filled.
      *>
      *> EXPECTED VALUES, DERIVED:
      *>   S1  the callee sees FA whole, capacity 2 (the fixed table's count)
      *>                                                      = habcdef, 2
      *>   R1  14.2.3 GR8: BY REFERENCE the callee's stores are the caller's:
      *>       IL (2, 1) := "X" is FA's second element's first FI occurrence;
      *>       DL (2) := "Y" is its DF                        = habcYXf
      *>   S2/R2 BY CONTENT (14.2.3 GR9): the callee works on a copy
      *>                                                      = habcYXf
      *>   V0  VG: h, [a b c d] [e f] [g h i]                 = habcdefghi, 3
      *>   S3  the fixed formal sees the first two elements, each IL cut to
      *>       two occurrences ("d" superfluous, the third element not moved)
      *>                                                      = habcef_
      *>   R3  GR8 again: LD (1) := "Q" and LI (1, 1) := "R" are VG's first
      *>       element and its first IL occurrence; the occurrences the formal
      *>       cannot see keep their values and the capacity stays 3
      *>                                                      = hQRcdefghi, 3
      *>   S4/R4 BY CONTENT: the callee sees the changed VG and VG is unchanged
      *>   RT1 14.9.4.4 GR4 with 14.8.3.2: a variable-length RETURNING item
      *>       delivered to a fixed group, cut as S3 is       = habcef_
      *>   RT2 the fixed RETURNING item delivered to a variable-length group
      *>       takes capacity 2                               = habcdef, 2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2690CAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-C PIC 9.
       01 FA.
          05 FH PIC X VALUE "h".
          05 TF OCCURS 2.
             10 DF PIC X.
             10 FI PIC X OCCURS 2.
       01 FB.
          05 FBH PIC X VALUE "-".
          05 FBT OCCURS 2.
             10 FBD PIC X VALUE "-".
             10 FBI PIC X OCCURS 2 VALUE "-".
       01 VG.
          05 VH PIC X VALUE "h".
          05 VT OCCURS DYNAMIC CAPACITY IN CV FROM 1.
             10 VD PIC X.
             10 VI PIC X OCCURS DYNAMIC CAPACITY IN CVI FROM 1.
       01 VR.
          05 VRH PIC X VALUE "-".
          05 VRT OCCURS DYNAMIC CAPACITY IN CVR FROM 1.
             10 VRD PIC X.
             10 VRI PIC X OCCURS DYNAMIC CAPACITY IN CVRI FROM 1.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "a" TO DF (1)
           MOVE "b" TO FI (1, 1)
           MOVE "c" TO FI (1, 2)
           MOVE "d" TO DF (2)
           MOVE "e" TO FI (2, 1)
           MOVE "f" TO FI (2, 2)
           CALL "PB2690SR" AS NESTED USING BY REFERENCE FA
           DISPLAY "R1=[" FA "]"
           CALL "PB2690SR" AS NESTED USING BY CONTENT FA
           DISPLAY "R2=[" FA "]"
           MOVE "a" TO VD (1)
           MOVE "b" TO VI (1, 1)
           MOVE "c" TO VI (1, 2)
           MOVE "d" TO VI (1, 3)
           MOVE "e" TO VD (2)
           MOVE "f" TO VI (2, 1)
           MOVE "g" TO VD (3)
           MOVE "h" TO VI (3, 1)
           MOVE "i" TO VI (3, 2)
           MOVE CV TO WS-C
           DISPLAY "V0=" WS-C " [" VG "]"
           CALL "PB2690FX" AS NESTED USING BY REFERENCE VG
           MOVE CV TO WS-C
           DISPLAY "R3=" WS-C " [" VG "]"
           CALL "PB2690FX" AS NESTED USING BY CONTENT VG
           MOVE CV TO WS-C
           DISPLAY "R4=" WS-C " [" VG "]"
           CALL "PB2690RV" AS NESTED RETURNING FB
           DISPLAY "RT1=[" FB "]"
           CALL "PB2690RF" AS NESTED RETURNING VR
           MOVE CVR TO WS-C
           DISPLAY "RT2=" WS-C " [" VR "]"
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2690SR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-L PIC 9.
       LINKAGE SECTION.
       01 L.
          05 LH PIC X.
          05 TL OCCURS DYNAMIC CAPACITY IN CL FROM 1.
             10 DL PIC X.
             10 IL PIC X OCCURS DYNAMIC CAPACITY IN CIL FROM 1.
       PROCEDURE DIVISION USING L.
           MOVE CL TO WS-L
           DISPLAY "S=" WS-L " [" L "]"
           MOVE "X" TO IL (2, 1)
           MOVE "Y" TO DL (2)
           GOBACK.
       END PROGRAM PB2690SR.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2690FX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LF.
          05 LFH PIC X.
          05 LFT OCCURS 2.
             10 LD PIC X.
             10 LI PIC X OCCURS 2.
       PROCEDURE DIVISION USING LF.
           DISPLAY "S=[" LF "]"
           MOVE "Q" TO LD (1)
           MOVE "R" TO LI (1, 1)
           GOBACK.
       END PROGRAM PB2690FX.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2690RV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RV.
          05 RHX PIC X.
          05 RTX OCCURS DYNAMIC CAPACITY IN CR FROM 1.
             10 RDX PIC X.
             10 RIX PIC X OCCURS DYNAMIC CAPACITY IN CRI FROM 1.
       PROCEDURE DIVISION RETURNING RV.
           MOVE "h" TO RHX
           MOVE "a" TO RDX (1)
           MOVE "b" TO RIX (1, 1)
           MOVE "c" TO RIX (1, 2)
           MOVE "d" TO RIX (1, 3)
           MOVE "e" TO RDX (2)
           MOVE "f" TO RIX (2, 1)
           MOVE "g" TO RDX (3)
           MOVE "h" TO RIX (3, 1)
           GOBACK.
       END PROGRAM PB2690RV.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2690RF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 XF.
          05 XH PIC X.
          05 XT OCCURS 2.
             10 XD PIC X.
             10 XI PIC X OCCURS 2.
       PROCEDURE DIVISION RETURNING XF.
           MOVE "h" TO XH
           MOVE "a" TO XD (1)
           MOVE "b" TO XI (1, 1)
           MOVE "c" TO XI (1, 2)
           MOVE "d" TO XD (2)
           MOVE "e" TO XI (2, 1)
           MOVE "f" TO XI (2, 2)
           GOBACK.
       END PROGRAM PB2690RF.
       END PROGRAM PB2690CAL.
*>--- test
*> id: pb2690_fixed_group_vlg_element_tables_invoke
*> rules: [GR-14.2.3-8, SR-14.8.2.2-2]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB2690 - A FIXED-LENGTH GROUP OPPOSITE A DYNAMIC-CAPACITY TABLE
      *> OF VARIABLE-LENGTH ELEMENTS, ACROSS AN INVOKE BOUNDARY, IN BOTH
      *> DIRECTIONS. The INVOKE twin of pb2690_fixed_group_vlg_element_tables_call.
      *>
      *> 14.8.2.2 2): "If either the formal parameter or the argument is a
      *> variable length group, the formal parameter and the argument shall be
      *> compatible, as described in 8.5.1.12", and 8.5.1.12.1 admits a
      *> fixed-length group on the other side. The elements of FA's fixed table
      *> and of the formal's dynamic-capacity table correspond (8.5.1.12.3
      *> sentence 2) and the fixed tables are treated as dynamic-capacity tables
      *> of their fixed occurrence counts (sentence 3). This used to stop the run
      *> with a not-implemented naming the flat span adapter, because the fixed
      *> group's element layout did not travel with its image.
      *>
      *> EXPECTED VALUES, DERIVED:
      *>   S1  the method sees FA whole, capacity 2               = habcdef, 2
      *>   R1  14.2.3 GR8: IL (2, 1) := "X" and DL (2) := "Y" are FA's
      *>       second element's first FI occurrence and its DF    = habcYXf
      *>   S2  the fixed formal sees VG's first two elements, each IL cut to
      *>       two occurrences (14.6.9.2: superfluous elements are not moved,
      *>       a missing occurrence is space filled)              = habcef_
      *>   R2  GR8 again: LD (1) := "Q" and LI (1, 1) := "R" are VG's first
      *>       element and its first IL occurrence; the others keep their
      *>       values and the capacity stays 3                    = hQRcdefghi, 3
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2690VI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB2690C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB2690C.
       01 WS-C PIC 9.
       01 FA.
          05 FH PIC X VALUE "h".
          05 TF OCCURS 2.
             10 DF PIC X.
             10 FI PIC X OCCURS 2.
       01 VG.
          05 VH PIC X VALUE "h".
          05 VT OCCURS DYNAMIC CAPACITY IN CV FROM 1.
             10 VD PIC X.
             10 VI PIC X OCCURS DYNAMIC CAPACITY IN CVI FROM 1.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "a" TO DF (1)
           MOVE "b" TO FI (1, 1)
           MOVE "c" TO FI (1, 2)
           MOVE "d" TO DF (2)
           MOVE "e" TO FI (2, 1)
           MOVE "f" TO FI (2, 2)
           INVOKE PB2690C "NEW" RETURNING O
           INVOKE O "TOVAR" USING FA
           DISPLAY "R1=[" FA "]"
           MOVE "a" TO VD (1)
           MOVE "b" TO VI (1, 1)
           MOVE "c" TO VI (1, 2)
           MOVE "d" TO VI (1, 3)
           MOVE "e" TO VD (2)
           MOVE "f" TO VI (2, 1)
           MOVE "g" TO VD (3)
           MOVE "h" TO VI (3, 1)
           MOVE "i" TO VI (3, 2)
           INVOKE O "TOFIXED" USING VG
           MOVE CV TO WS-C
           DISPLAY "R2=" WS-C " [" VG "]"
           GOBACK.
       END PROGRAM PB2690VI.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB2690C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.

       METHOD-ID. TOVAR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 LH PIC X.
          05 TL OCCURS DYNAMIC CAPACITY IN CL FROM 1.
             10 DL PIC X.
             10 IL PIC X OCCURS DYNAMIC CAPACITY IN CIL FROM 1.
       PROCEDURE DIVISION USING L.
       MAIN-P.
           DISPLAY "S1=" CL " [" L "]"
           MOVE "X" TO IL (2, 1)
           MOVE "Y" TO DL (2).
       END METHOD TOVAR.

       METHOD-ID. TOFIXED.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LF.
          05 LH PIC X.
          05 LT OCCURS 2.
             10 LD PIC X.
             10 LI PIC X OCCURS 2.
       PROCEDURE DIVISION USING LF.
       MAIN-P.
           DISPLAY "S2=[" LF "]"
           MOVE "Q" TO LD (1)
           MOVE "R" TO LI (1, 1).
       END METHOD TOFIXED.

       END OBJECT.
       END CLASS PB2690C.
*>--- test
*> id: pb965_fixed_group_vlg_invoke
*> rules: [GR-14.2.3-8, SR-14.8.2.2-2]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB965 - A FIXED-LENGTH GROUP ARGUMENT INTO A VARIABLE-LENGTH GROUP FORMAL OF A METHOD.
      *>
      *> The INVOKE twin of pb965_fixed_group_vlg_boundary. 14.8.2.2: "If either the formal parameter or the
      *> argument is a variable length group, the formal parameter and the argument shall be compatible, as
      *> described in 8.5.1.12" - and 8.5.1.12.1 admits a fixed-length group on one side. ST starts at
      *> relative position 2 as L1 does, so they correspond (8.5.1.12.2) and ST crosses as a table of its
      *> fixed 3 occurrences (8.5.1.12.3). This used to stop the run with a not-implemented "Tier-C byte
      *> island" that blamed a dynamic member the FIXED argument does not have.
      *>
      *> EXPECTED VALUES, DERIVED:
      *>   M   - the formal sees capacity 3 and [CD][TTT][EF].
      *>   SG  - 14.2.3 GR8: the method's stores L0 := qq and L1(2) := u are visible in the argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965VI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB965C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB965C.
       01 SG.
          05 S1 PIC X(2) VALUE "CD".
          05 ST PIC X OCCURS 3 VALUE "T".
          05 S3 PIC X(2) VALUE "EF".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB965C "NEW" RETURNING O
           INVOKE O "XFER" USING SG
           DISPLAY "SG=[" SG "]"
           GOBACK.
       END PROGRAM PB965VI.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB965C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.

       METHOD-ID. XFER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG.
          05 L0 PIC X(2).
          05 L1 PIC X OCCURS DYNAMIC CAPACITY IN LCAP.
          05 L3 PIC X(2).
       PROCEDURE DIVISION USING LG.
       MAIN-P.
           DISPLAY "M  LCAP=" LCAP " [" L0 "][" L1(1) L1(2) L1(3)
               "][" L3 "]"
           MOVE "qq" TO L0
           MOVE "u" TO L1(2).
       END METHOD XFER.

       END OBJECT.
       END CLASS PB965C.
*>--- test
*> id: pb965_vlg_into_fixed_boundary
*> rules: [GR-14.2.3-8, SR-14.8.2.2-2]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB965 (finisher) - A VARIABLE-LENGTH GROUP ARGUMENT INTO A FIXED-LENGTH GROUP FORMAL, and
      *> the mixed RETURNING pair, on an AS NESTED CALL.
      *>
      *> 14.8.2.2: "If either the formal parameter or the argument is a variable length group, the formal
      *> parameter and the argument shall be compatible, as described in 8.5.1.12". 14.8.2.2 rule 1 (the
      *> formal "shall be described with the same number or a smaller number of bytes as the corresponding
      *> argument") binds the fixed side, and 8.5.1.12.3 sets the lengths it compares: "For purposes of
      *> determining compatibility, the dynamic-capacity table is considered to be the same length as the
      *> corresponding table". VG's VT corresponds to LF's 3-occurrence LT, so VG counts 2+3+2 = 7 against
      *> LF's 7. The compiler used to compare VG's collapsed width (5, one element for VT) and refuse this
      *> source (COBOL1688), and the two RETURNING pairs too (COBOL1736) - although 14.8.3.2 applies
      *> its length rule only when "neither of them is strongly typed or a variable length group".
      *>
      *> EXPECTED VALUES, DERIVED:
      *>   LF   - VT has capacity 2 opposite a 3-occurrence table; 14.6.9.2 fits it: the missing third
      *>          occurrence is space filled -> [ghkl ij].
      *>   VG   - 14.2.3 GR8 ("operates as if the formal parameter occupies the same storage area as the
      *>          argument"): L1 := qq reaches V1. The callee stores nothing into an occurrence past
      *>          the argument table's capacity (8.5.1.9.3 creates one only for a receiving
      *>          reference), so VCAP stays 2.
      *>   LC   - BY CONTENT, the same view; the callee's MOVE never reaches VG (14.2.3 GR9).
      *>   LP   - a table-less formal of 2 characters is a PREFIX (14.8.2.2 rule 1); VT lies past its last
      *>          character (8.5.1.12.2's last sentence). P1 := PP reaches V1 and the rest of VG survives.
      *>   VG2  - RETURNING a FIXED item into VG: RT's 3 occurrences become VT at capacity 3 (8.5.1.12.3).
      *>   SG   - RETURNING a variable-length item into a fixed SG: WT's 3 occurrences fill ST.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SG.
          05 S1 PIC X(2) VALUE "CD".
          05 ST PIC X OCCURS 3 VALUE "T".
          05 S3 PIC X(2) VALUE "EF".
       01 VG.
          05 V1 PIC X(2).
          05 VT PIC X OCCURS DYNAMIC CAPACITY IN VCAP.
          05 V3 PIC X(2).
       PROCEDURE DIVISION.
           MOVE "gh" TO V1 MOVE "ij" TO V3
           MOVE "k" TO VT(1) MOVE "l" TO VT(2)
           CALL "PB965FF" AS NESTED USING VG
           DISPLAY "VG=[" V1 "][" VT(1) VT(2) "][" V3 "] VCAP=" VCAP
           CALL "PB965FC" AS NESTED USING BY CONTENT VG
           DISPLAY "VGC=[" V1 "][" VT(1) VT(2) "][" V3 "] VCAP=" VCAP
           CALL "PB965FP" AS NESTED USING VG
           DISPLAY "VGP=[" V1 "][" VT(1) VT(2) "][" V3 "] VCAP=" VCAP
           CALL "PB965FR" AS NESTED RETURNING VG
           DISPLAY "VG2=[" V1 "][" VT(1) VT(2) VT(3) "][" V3 "] VCAP="
               VCAP
           CALL "PB965FV" AS NESTED RETURNING SG
           DISPLAY "SG=[" SG "]"
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965FF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LF.
          05 L1 PIC X(2).
          05 LT PIC X OCCURS 3.
          05 L3 PIC X(2).
       PROCEDURE DIVISION USING LF.
           DISPLAY "LF=[" LF "]"
           MOVE "qq" TO L1
           GOBACK.
       END PROGRAM PB965FF.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965FC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LC.
          05 C1 PIC X(2).
          05 CT PIC X OCCURS 3.
          05 C3 PIC X(2).
       PROCEDURE DIVISION USING LC.
           DISPLAY "LC=[" LC "]"
           MOVE ALL "z" TO LC
           GOBACK.
       END PROGRAM PB965FC.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965FP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP.
          05 P1 PIC X(2).
       PROCEDURE DIVISION USING LP.
           DISPLAY "LP=[" LP "]"
           MOVE "PP" TO P1
           GOBACK.
       END PROGRAM PB965FP.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965FR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RFX.
          05 R1 PIC X(2).
          05 RT PIC X OCCURS 3.
          05 R3 PIC X(2).
       PROCEDURE DIVISION RETURNING RFX.
           MOVE "mnopqrs" TO RFX
           GOBACK.
       END PROGRAM PB965FR.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965FV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RV.
          05 W1 PIC X(2).
          05 WT PIC X OCCURS DYNAMIC CAPACITY IN WCAP.
          05 W3 PIC X(2).
       PROCEDURE DIVISION RETURNING RV.
           MOVE "tu" TO W1 MOVE "yz" TO W3
           MOVE "v" TO WT(1) MOVE "w" TO WT(2) MOVE "x" TO WT(3)
           GOBACK.
       END PROGRAM PB965FV.
       END PROGRAM PB965F.
*>--- test
*> id: pb965_vlg_into_fixed_invoke
*> rules: [GR-14.2.3-8, SR-14.8.2.2-2]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB965 (finisher) - A VARIABLE-LENGTH GROUP ARGUMENT INTO A FIXED-LENGTH GROUP FORMAL OF A
      *> METHOD, and both mixed RETURNING pairs of an INVOKE.
      *>
      *> The INVOKE twin of pb965_vlg_into_fixed_boundary. 14.8.2.2: "If either the formal parameter or the
      *> argument is a variable length group, the formal parameter and the argument shall be compatible, as
      *> described in 8.5.1.12"; 14.8.3.2 says the same of a RETURNING pair and applies its length rule only
      *> when "neither of them is strongly typed or a variable length group". The compiler refused both
      *> RETURNING pairs (COBOL0828, "character length mismatch (formal 7, argument 5)") by comparing the
      *> variable-length group's collapsed width.
      *>
      *> EXPECTED VALUES, DERIVED:
      *>   LF   - VT has capacity 2 opposite LF's 3-occurrence LT; 14.6.9.2 space fills the third -> [ghkl ij].
      *>   SG   - the method's variable-length returning item LR (capacity 3) into the fixed SG (8.5.1.12.3).
      *>   VG   - 14.2.3 GR8: L1 := qq and LT(1..3) := m n o reach VG. LT(3) is a receiving reference to
      *>          VT with a subscript that "exceeds the current capacity of the table", so 8.5.1.9.3
      *>          creates the third occurrence and VCAP becomes 3 (kb/Work PB2690).
      *>   VG2  - the second method returns a FIXED item into VG: its 3 occurrences become VT at capacity 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965FI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB965FK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB965FK.
       01 SG.
          05 S1 PIC X(2) VALUE "CD".
          05 ST PIC X OCCURS 3 VALUE "T".
          05 S3 PIC X(2) VALUE "EF".
       01 VG.
          05 V1 PIC X(2).
          05 VT PIC X OCCURS DYNAMIC CAPACITY IN VCAP.
          05 V3 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "gh" TO V1 MOVE "ij" TO V3
           MOVE "k" TO VT(1) MOVE "l" TO VT(2)
           INVOKE PB965FK "NEW" RETURNING O
           INVOKE O "XFER" USING VG RETURNING SG
           DISPLAY "SG=[" SG "]"
           DISPLAY "VG=[" V1 "][" VT(1) VT(2) VT(3) "][" V3 "] VCAP="
               VCAP
           INVOKE O "FIXR" RETURNING VG
           DISPLAY "VG2=[" V1 "][" VT(1) VT(2) VT(3) "][" V3 "] VCAP="
               VCAP
           GOBACK.
       END PROGRAM PB965FI.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB965FK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.

       METHOD-ID. XFER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LF.
          05 L1 PIC X(2).
          05 LT PIC X OCCURS 3.
          05 L3 PIC X(2).
       01 LR.
          05 R1 PIC X(2).
          05 RT PIC X OCCURS DYNAMIC CAPACITY IN RCAP.
          05 R3 PIC X(2).
       PROCEDURE DIVISION USING LF RETURNING LR.
       MAIN-P.
           DISPLAY "LF=[" LF "]"
           MOVE "qq" TO L1
           MOVE "m" TO LT(1) MOVE "n" TO LT(2) MOVE "o" TO LT(3)
           MOVE "tu" TO R1 MOVE "yz" TO R3
           MOVE "v" TO RT(1) MOVE "w" TO RT(2) MOVE "x" TO RT(3).
       END METHOD XFER.

       METHOD-ID. FIXR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RFX.
          05 F1 PIC X(2).
          05 FT PIC X OCCURS 3.
          05 F3 PIC X(2).
       PROCEDURE DIVISION RETURNING RFX.
       MAIN-P.
           MOVE "mnopqrs" TO RFX.
       END METHOD FIXR.

       END OBJECT.
       END CLASS PB965FK.
