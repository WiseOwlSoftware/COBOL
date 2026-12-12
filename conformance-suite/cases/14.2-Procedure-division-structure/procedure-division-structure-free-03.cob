*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb965_fixed_group_vlg_boundary
*> rules: [GR-14.2.3-8, SR-14.8.2.2-2, GR-14.9.4.4-4]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB965 - A FIXED-LENGTH GROUP OPPOSITE A VARIABLE-LENGTH GROUP ACROSS A CALL BOUNDARY.
      *>
      *> 14.8.2.2: "If either the formal parameter or the argument is a variable length group, the formal
      *> parameter and the argument shall be compatible, as described in 8.5.1.12, Variable-length groups."
      *> 8.5.1.12.1 admits the pair ("only one of the operands may be a variable-length group"). 14.8.3.2 says
      *> the same of a RETURNING pair. 8.5.1.12.2: "Two tables correspond if at least one of them is a
      *> dynamic-capacity table and they occupy the same relative byte positions within their groups" - ST
      *> (and the alias's AQ, and the returning items' tables) start at relative position 2, as the dynamic
      *> table does. 8.5.1.12.3 treats the fixed table "as though it were a dynamic-capacity table whose
      *> capacity is either its fixed number of occurrences", so it crosses at capacity 3.
      *> This used to cross as an EMPTY carrier (capacity 0, every field blank) and the callee's stores were
      *> lost - a silent wrong answer; RETURNING a fixed group into a variable-length receiver aborted.
      *>
      *> EXPECTED VALUES, DERIVED:
      *>   N/X - the formal sees the argument's own content: capacity 3, [CD][TTT][EF].
      *>   C1  - 14.2.3 GR8 ("operates as if the formal parameter occupies the same storage area as the
      *>         argument"): L0 := qq and L1(2) := u land in SG, so SRC = AB qq TuT EF.
      *>   C2  - the same through a level-66 THROUGH alias (13.18.45.4 GR2 - a group item): ab qq tut ef.
      *>   C3  - a separately compiled callee (no AS NESTED), BY REFERENCE: rr and L1(3) := v land.
      *>   C4  - 14.2.3 GR9, BY CONTENT: a copy - the callee's stores reach nothing, SRC is unchanged.
      *>   R1  - 14.6.5 / 14.8.3.2: the fixed returning item's content mnopqrs lands in VG, its table
      *>         at capacity 3 (8.5.1.12.3).
      *>   R2  - the reverse: a capacity-2 dynamic table into a 3-occurrence fixed table; 14.6.9.2's rule
      *>         for a non-dynamic receiving table space-fills the remaining element: tu vw_ yz.
      *>   M1/M2 - 14.9.25.4 GR9 between LEAD and VG: LA (at position 0) is opposite V1's plain bytes and so
      *>         corresponds to NOTHING; only LB (at position 2) corresponds to VT. VT takes bbb, V1 takes aa,
      *>         and the move back returns zz bbb cc.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC.
          05 S0 PIC X(2) VALUE "AB".
          05 SG.
             10 S1 PIC X(2) VALUE "CD".
             10 ST PIC X OCCURS 3 VALUE "T".
             10 S3 PIC X(2) VALUE "EF".
       01 ASRC.
          05 A0 PIC X(2) VALUE "ab".
          05 A1 PIC X(2) VALUE "cd".
          05 AQ PIC X OCCURS 3 VALUE "t".
          05 A3 PIC X(2) VALUE "ef".
       66 AALIAS RENAMES A1 THROUGH A3.
       01 LEAD.
          05 LA PIC X OCCURS 2 VALUE "a".
          05 LB PIC X OCCURS 3 VALUE "b".
          05 LC PIC X(2) VALUE "cc".
       01 VG.
          05 V1 PIC X(2).
          05 VT PIC X OCCURS DYNAMIC CAPACITY IN VCAP.
          05 V3 PIC X(2).
       01 FG.
          05 F1 PIC X(2).
          05 FT PIC X OCCURS 3.
          05 F3 PIC X(2).
       PROCEDURE DIVISION.
           CALL "PB965N" AS NESTED USING SG
           DISPLAY "C1 SRC=[" SRC "]"
           CALL "PB965N" AS NESTED USING AALIAS
           DISPLAY "C2 ASRC=[" ASRC "]"
           CALL "PB965X" USING SG
           DISPLAY "C3 SRC=[" SRC "]"
           CALL "PB965X" USING BY CONTENT SG
           DISPLAY "C4 SRC=[" SRC "]"
           CALL "PB965F" RETURNING VG
           DISPLAY "R1 VCAP=" VCAP " VG=[" V1 "][" VT(1) VT(2) VT(3)
               "][" V3 "]"
           CALL "PB965V" RETURNING FG
           DISPLAY "R2 FG=[" FG "]"
           MOVE LEAD TO VG
           DISPLAY "M1 VCAP=" VCAP " VG=[" V1 "][" VT(1) VT(2) VT(3)
               "][" V3 "]"
           MOVE "zz" TO V1
           MOVE VG TO LEAD
           DISPLAY "M2 LEAD=[" LEAD "]"
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG.
          05 L0 PIC X(2).
          05 L1 PIC X OCCURS DYNAMIC CAPACITY IN LCAP.
          05 L3 PIC X(2).
       PROCEDURE DIVISION USING LG.
           DISPLAY "N  LCAP=" LCAP " [" L0 "][" L1(1) L1(2) L1(3)
               "][" L3 "]"
           MOVE "qq" TO L0
           MOVE "u" TO L1(2)
           GOBACK.
       END PROGRAM PB965N.
       END PROGRAM PB965M.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965X.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG.
          05 L0 PIC X(2).
          05 L1 PIC X OCCURS DYNAMIC CAPACITY IN LCAP.
          05 L3 PIC X(2).
       PROCEDURE DIVISION USING LG.
           DISPLAY "X  LCAP=" LCAP " [" L0 "][" L1(1) L1(2) L1(3)
               "][" L3 "]"
           MOVE "rr" TO L0
           MOVE "v" TO L1(3)
           GOBACK.
       END PROGRAM PB965X.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RFX.
          05 R1 PIC X(2).
          05 RT PIC X OCCURS 3.
          05 R3 PIC X(2).
       PROCEDURE DIVISION RETURNING RFX.
           MOVE "mnopqrs" TO RFX
           GOBACK.
       END PROGRAM PB965F.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965V.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RV.
          05 W1 PIC X(2).
          05 WT PIC X OCCURS DYNAMIC CAPACITY IN WCAP.
          05 W3 PIC X(2).
       PROCEDURE DIVISION RETURNING RV.
           MOVE "tu" TO W1
           MOVE "yz" TO W3
           MOVE "v" TO WT(1)
           MOVE "w" TO WT(2)
           GOBACK.
       END PROGRAM PB965V.
*>--- test
*> id: pb5922-call-content-pointer-move-rule-2002
*> rules: [GR-14.2.3-9]
*> portable: unverified
*>---
      *> kb/Work PB5922 - a diagnostic at --std 2002 cites the rule of 2002. A POINTER passed BY CONTENT to a PIC X(8)
      *> formal of a prototyped program is refused COBOL1688 under §2002:14.7.1.2.2: "Otherwise, the conformance rules are the same as for a MOVE statement"
      *>   cite.py: OK  §2002:14.7.1.2.2, item 2 d
      *> and a MOVE refuses a sender of class pointer under §2002:14.8.24.2 SR1: "The class of identifier-1 or identifier-2
      *> shall not be index, object, or pointer."  cite.py: OK  §2002:14.8.24.2 SR1
      *> The message names the MOVE rule of 2002, never the 2023 number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922P02S IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(8).
       PROCEDURE DIVISION USING L.
       END PROGRAM PB5922P02S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922P02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB5922P02S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
           CALL PB5922P02S USING BY CONTENT P
           STOP RUN.
       END PROGRAM PB5922P02.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922P02S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(8).
       PROCEDURE DIVISION USING L.
           GOBACK.
       END PROGRAM PB5922P02S.
*>--- test
*> id: pb5922-call-content-pointer-move-rule-2014
*> rules: [GR-14.2.3-9]
*> portable: unverified
*>---
      *> kb/Work PB5922 - a diagnostic at --std 2014 cites the rule of 2014. A POINTER passed BY CONTENT to a PIC X(8)
      *> formal of a prototyped program is refused COBOL1688 under §2014:14.8.1.2.2: "Otherwise, the conformance rules are the same as for a MOVE statement"
      *>   cite.py: OK  §2014:14.8.1.2.2, item 2 d
      *> and a MOVE refuses a sender of class pointer under §2014:14.9.24.2 SR1: "The class of identifier-1 or identifier-2
      *> shall not be index, object, or pointer."  cite.py: OK  §2014:14.9.24.2 SR1
      *> The message names the MOVE rule of 2014, never the 2023 number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922P14S IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(8).
       PROCEDURE DIVISION USING L.
       END PROGRAM PB5922P14S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922P14.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB5922P14S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
           CALL PB5922P14S USING BY CONTENT P
           STOP RUN.
       END PROGRAM PB5922P14.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922P14S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(8).
       PROCEDURE DIVISION USING L.
           GOBACK.
       END PROGRAM PB5922P14S.
*>--- test
*> id: pb640_call_argument_landing_legs_2002
*> rules: [GR-14.2.3-9]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB640 - the SCOPE of the activating-side landing: ISO 14.2.3 GR9 splits the
      *> argument crossing three ways, and only ONE of them is the COMPUTE the landing performs.
      *>
      *>   "The argument is used as the sending operand and the allocated record as the receiving
      *>    operand in the following:
      *>      - if the formal parameter is numeric, a COMPUTE statement without the ROUNDED phrase
      *>      - if the formal parameter is of class index, object, or pointer, a SET statement
      *>      - otherwise, a MOVE statement."
      *>
      *> and that whole list applies only to GR9's SECOND branch (a prototyped program, an AS
      *> NESTED CALL, a method, a function). GR9's FIRST branch - "a program for which there is no
      *> program-specifier in the REPOSITORY paragraph of the activating runtime element and there
      *> is no NESTED phrase specified on the CALL statement" - allocates a record "of the same
      *> length as the argument" and "that argument is moved to this allocated record without
      *> conversion". 14.8.2.3.3 draws the same partition for conformance (rule 1 vs rule 2).
      *>
      *> EXPECTED VALUES, DERIVED:
      *>  NOCONV - GR9 FIRST branch: PIC 9(4) = 1234 to a PIC 9(4) formal, no conversion => 1234.
      *>  IDXLEG - GR9's SET leg. An index data item is class INDEX (8.5.2.1 Table 2), NOT numeric,
      *>    so the crossing is a SET and "SET copies the occurrence number unchanged". IX is 3, so
      *>    the callee's TE (TI) is the third 2-character element of "ABCDEFGHIJ" => EF. This row
      *>    is the trap the landing's guard exists for: an index item's storage description carries
      *>    category Numeric with ZERO digit positions, so a numeric landing would store
      *>    value % 10**0 = 0 and this row would read the FIRST element's storage, not the third.
      *>  ANYLEN - GR9's ANY LENGTH bullet: the allocated record is "a data item of the same
      *>    category, usage, and length as the ARGUMENT", so n follows the argument => 7 then 3.
      *>  DYNLEN - (2014 and later only: the DYNAMIC LENGTH clause is a COBOL-2014 introduction,
      *>    so the 2002 copy of this golden carries every other leg and not this one.)
      *>    GR9's DYNAMIC LENGTH bullet: "a dynamic-length elementary item ... described
      *>    with the same dynamic-length-structure-name as the formal parameter" with the argument
      *>    moved into it => length 5, HELLO.
      *>  MOVELEG - GR9's "otherwise, a MOVE statement": X(7) "ABCDEFG" into an X(4) formal is
      *>    14.9.25.4 GR6 b)'s alphanumeric move, left-justified with truncation on the right
      *>    => ABCD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640LA02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N4 PIC 9(4) VALUE 1234.
       01 A7 PIC X(7) VALUE "ABCDEFG".
       01 A3 PIC XXX VALUE "XYZ".
       01 IX USAGE INDEX.
       01 MT.
          05 ME OCCURS 5 INDEXED BY MX PIC X.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB640LF02" USING BY CONTENT N4
      *> The index data item is set FROM AN INDEX-NAME: ISO 14.9.39.3 SR3 forbids
      *> arithmetic-expression-1 when identifier-1 is of class index (kb/Work PB212).
           SET MX TO 3
           SET IX TO MX
           CALL "PB640LI02" AS NESTED USING BY CONTENT IX
           CALL "PB640LN02" AS NESTED USING BY CONTENT A7
           CALL "PB640LN02" AS NESTED USING BY CONTENT A3
           CALL "PB640LM02" AS NESTED USING BY CONTENT A7
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640LI02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 TE PIC X(2) OCCURS 5 INDEXED BY TI.
       01 WI PIC X(2).
       LINKAGE SECTION.
       01 LI USAGE INDEX.
       PROCEDURE DIVISION USING LI.
       M1.
           MOVE "ABCDEFGHIJ" TO T
           SET TI TO LI
           MOVE TE (TI) TO WI
           DISPLAY "IDXLEG=[" WI "]"
           GOBACK.
       END PROGRAM PB640LI02.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640LN02.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC X ANY LENGTH.
       PROCEDURE DIVISION USING LN.
       M2.
           DISPLAY "ANYLEN=" FUNCTION LENGTH(LN) " V=" LN
           GOBACK.
       END PROGRAM PB640LN02.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640LM02.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LM PIC X(4).
       PROCEDURE DIVISION USING LM.
       M4.
           DISPLAY "MOVELEG=[" LM "]"
           GOBACK.
       END PROGRAM PB640LM02.
       END PROGRAM PB640LA02.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640LF02.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LF PIC 9(4).
       PROCEDURE DIVISION USING LF.
       M5.
           DISPLAY "NOCONV=" LF
           GOBACK.
       END PROGRAM PB640LF02.
*>--- test
*> id: pb640_call_argument_landing_legs_2014
*> rules: [GR-14.2.3-9]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB640 - the SCOPE of the activating-side landing: ISO 14.2.3 GR9 splits the
      *> argument crossing three ways, and only ONE of them is the COMPUTE the landing performs.
      *>
      *>   "The argument is used as the sending operand and the allocated record as the receiving
      *>    operand in the following:
      *>      - if the formal parameter is numeric, a COMPUTE statement without the ROUNDED phrase
      *>      - if the formal parameter is of class index, object, or pointer, a SET statement
      *>      - otherwise, a MOVE statement."
      *>
      *> and that whole list applies only to GR9's SECOND branch (a prototyped program, an AS
      *> NESTED CALL, a method, a function). GR9's FIRST branch - "a program for which there is no
      *> program-specifier in the REPOSITORY paragraph of the activating runtime element and there
      *> is no NESTED phrase specified on the CALL statement" - allocates a record "of the same
      *> length as the argument" and "that argument is moved to this allocated record without
      *> conversion". 14.8.2.3.3 draws the same partition for conformance (rule 1 vs rule 2).
      *>
      *> EXPECTED VALUES, DERIVED:
      *>  NOCONV - GR9 FIRST branch: PIC 9(4) = 1234 to a PIC 9(4) formal, no conversion => 1234.
      *>  IDXLEG - GR9's SET leg. An index data item is class INDEX (8.5.2.1 Table 2), NOT numeric,
      *>    so the crossing is a SET and "SET copies the occurrence number unchanged". IX is 3, so
      *>    the callee's TE (TI) is the third 2-character element of "ABCDEFGHIJ" => EF. This row
      *>    is the trap the landing's guard exists for: an index item's storage description carries
      *>    category Numeric with ZERO digit positions, so a numeric landing would store
      *>    value % 10**0 = 0 and this row would read the FIRST element's storage, not the third.
      *>  ANYLEN - GR9's ANY LENGTH bullet: the allocated record is "a data item of the same
      *>    category, usage, and length as the ARGUMENT", so n follows the argument => 7 then 3.
      *>  DYNLEN - (2014 and later only: the DYNAMIC LENGTH clause is a COBOL-2014 introduction,
      *>    so the 2002 copy of this golden carries every other leg and not this one.)
      *>    GR9's DYNAMIC LENGTH bullet: "a dynamic-length elementary item ... described
      *>    with the same dynamic-length-structure-name as the formal parameter" with the argument
      *>    moved into it => length 5, HELLO.
      *>  MOVELEG - GR9's "otherwise, a MOVE statement": X(7) "ABCDEFG" into an X(4) formal is
      *>    14.9.25.4 GR6 b)'s alphanumeric move, left-justified with truncation on the right
      *>    => ABCD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640LA14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N4 PIC 9(4) VALUE 1234.
       01 A7 PIC X(7) VALUE "ABCDEFG".
       01 A3 PIC XXX VALUE "XYZ".
       01 IX USAGE INDEX.
       01 MT.
          05 ME OCCURS 5 INDEXED BY MX PIC X.
       01 DL PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB640LF14" USING BY CONTENT N4
      *> The index data item is set FROM AN INDEX-NAME: ISO 14.9.39.3 SR3 forbids
      *> arithmetic-expression-1 when identifier-1 is of class index (kb/Work PB212).
           SET MX TO 3
           SET IX TO MX
           CALL "PB640LI14" AS NESTED USING BY CONTENT IX
           CALL "PB640LN14" AS NESTED USING BY CONTENT A7
           CALL "PB640LN14" AS NESTED USING BY CONTENT A3
           MOVE "HELLO" TO DL
           CALL "PB640LD14" AS NESTED USING BY CONTENT DL
           CALL "PB640LM14" AS NESTED USING BY CONTENT A7
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640LI14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 TE PIC X(2) OCCURS 5 INDEXED BY TI.
       01 WI PIC X(2).
       LINKAGE SECTION.
       01 LI USAGE INDEX.
       PROCEDURE DIVISION USING LI.
       M1.
           MOVE "ABCDEFGHIJ" TO T
           SET TI TO LI
           MOVE TE (TI) TO WI
           DISPLAY "IDXLEG=[" WI "]"
           GOBACK.
       END PROGRAM PB640LI14.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640LN14.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC X ANY LENGTH.
       PROCEDURE DIVISION USING LN.
       M2.
           DISPLAY "ANYLEN=" FUNCTION LENGTH(LN) " V=" LN
           GOBACK.
       END PROGRAM PB640LN14.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640LD14.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LD PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION USING LD.
       M3.
           DISPLAY "DYNLEN=" FUNCTION LENGTH(LD) " V=" LD
           GOBACK.
       END PROGRAM PB640LD14.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640LM14.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LM PIC X(4).
       PROCEDURE DIVISION USING LM.
       M4.
           DISPLAY "MOVELEG=[" LM "]"
           GOBACK.
       END PROGRAM PB640LM14.
       END PROGRAM PB640LA14.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640LF14.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LF PIC 9(4).
       PROCEDURE DIVISION USING LF.
       M5.
           DISPLAY "NOCONV=" LF
           GOBACK.
       END PROGRAM PB640LF14.
*>--- test
*> id: pb640_call_argument_landing_legs_2023
*> rules: [GR-14.2.3-9]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB640 - the SCOPE of the activating-side landing: ISO 14.2.3 GR9 splits the
      *> argument crossing three ways, and only ONE of them is the COMPUTE the landing performs.
      *>
      *>   "The argument is used as the sending operand and the allocated record as the receiving
      *>    operand in the following:
      *>      - if the formal parameter is numeric, a COMPUTE statement without the ROUNDED phrase
      *>      - if the formal parameter is of class index, object, or pointer, a SET statement
      *>      - otherwise, a MOVE statement."
      *>
      *> and that whole list applies only to GR9's SECOND branch (a prototyped program, an AS
      *> NESTED CALL, a method, a function). GR9's FIRST branch - "a program for which there is no
      *> program-specifier in the REPOSITORY paragraph of the activating runtime element and there
      *> is no NESTED phrase specified on the CALL statement" - allocates a record "of the same
      *> length as the argument" and "that argument is moved to this allocated record without
      *> conversion". 14.8.2.3.3 draws the same partition for conformance (rule 1 vs rule 2).
      *>
      *> EXPECTED VALUES, DERIVED:
      *>  NOCONV - GR9 FIRST branch: PIC 9(4) = 1234 to a PIC 9(4) formal, no conversion => 1234.
      *>  IDXLEG - GR9's SET leg. An index data item is class INDEX (8.5.2.1 Table 2), NOT numeric,
      *>    so the crossing is a SET and "SET copies the occurrence number unchanged". IX is 3, so
      *>    the callee's TE (TI) is the third 2-character element of "ABCDEFGHIJ" => EF. This row
      *>    is the trap the landing's guard exists for: an index item's storage description carries
      *>    category Numeric with ZERO digit positions, so a numeric landing would store
      *>    value % 10**0 = 0 and this row would read the FIRST element's storage, not the third.
      *>  ANYLEN - GR9's ANY LENGTH bullet: the allocated record is "a data item of the same
      *>    category, usage, and length as the ARGUMENT", so n follows the argument => 7 then 3.
      *>  DYNLEN - (2014 and later only: the DYNAMIC LENGTH clause is a COBOL-2014 introduction,
      *>    so the 2002 copy of this golden carries every other leg and not this one.)
      *>    GR9's DYNAMIC LENGTH bullet: "a dynamic-length elementary item ... described
      *>    with the same dynamic-length-structure-name as the formal parameter" with the argument
      *>    moved into it => length 5, HELLO.
      *>  MOVELEG - GR9's "otherwise, a MOVE statement": X(7) "ABCDEFG" into an X(4) formal is
      *>    14.9.25.4 GR6 b)'s alphanumeric move, left-justified with truncation on the right
      *>    => ABCD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640LA23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N4 PIC 9(4) VALUE 1234.
       01 A7 PIC X(7) VALUE "ABCDEFG".
       01 A3 PIC XXX VALUE "XYZ".
       01 IX USAGE INDEX.
       01 MT.
          05 ME OCCURS 5 INDEXED BY MX PIC X.
       01 DL PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB640LF23" USING BY CONTENT N4
      *> The index data item is set FROM AN INDEX-NAME: ISO 14.9.39.3 SR3 forbids
      *> arithmetic-expression-1 when identifier-1 is of class index (kb/Work PB212).
           SET MX TO 3
           SET IX TO MX
           CALL "PB640LI23" AS NESTED USING BY CONTENT IX
           CALL "PB640LN23" AS NESTED USING BY CONTENT A7
           CALL "PB640LN23" AS NESTED USING BY CONTENT A3
           MOVE "HELLO" TO DL
           CALL "PB640LD23" AS NESTED USING BY CONTENT DL
           CALL "PB640LM23" AS NESTED USING BY CONTENT A7
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640LI23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 TE PIC X(2) OCCURS 5 INDEXED BY TI.
       01 WI PIC X(2).
       LINKAGE SECTION.
       01 LI USAGE INDEX.
       PROCEDURE DIVISION USING LI.
       M1.
           MOVE "ABCDEFGHIJ" TO T
           SET TI TO LI
           MOVE TE (TI) TO WI
           DISPLAY "IDXLEG=[" WI "]"
           GOBACK.
       END PROGRAM PB640LI23.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640LN23.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC X ANY LENGTH.
       PROCEDURE DIVISION USING LN.
       M2.
           DISPLAY "ANYLEN=" FUNCTION LENGTH(LN) " V=" LN
           GOBACK.
       END PROGRAM PB640LN23.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640LD23.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LD PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION USING LD.
       M3.
           DISPLAY "DYNLEN=" FUNCTION LENGTH(LD) " V=" LD
           GOBACK.
       END PROGRAM PB640LD23.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640LM23.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LM PIC X(4).
       PROCEDURE DIVISION USING LM.
       M4.
           DISPLAY "MOVELEG=[" LM "]"
           GOBACK.
       END PROGRAM PB640LM23.
       END PROGRAM PB640LA23.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640LF23.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LF PIC 9(4).
       PROCEDURE DIVISION USING LF.
       M5.
           DISPLAY "NOCONV=" LF
           GOBACK.
       END PROGRAM PB640LF23.
*>--- test
*> id: pb970-pointer-by-content-prototype-alnum-formal
*> rules: [GR-14.2.3-9]
*> portable: unverified
*>---
      *> kb/Work PB970 arm 2 - the OTHER ARM of the pointer-image
      *> pairing. tests/conformance/2002/pb970_pointer_by_content_
      *> storage_image.cob pins that a POINTER passed BY CONTENT to a
      *> same-length PIC X(8) formal conforms when the program is
      *> called with no program-specifier and no NESTED phrase
      *> (ISO 14.8.2.3.3 rule 1: "the formal parameter shall be of the
      *> same length as the corresponding argument"). Here the caller
      *> names the program in a program-specifier of its REPOSITORY
      *> paragraph, so rule 2 governs instead, and rule 2d says "the
      *> conformance rules are the same as for a MOVE statement with
      *> the argument as the sending operand" - and 14.9.25.3 SR1: "The
      *> class of identifier-1 or identifier-2 shall not be index,
      *> message-tag, object, or pointer." The pairing is refused at
      *> compile time; it must never reach the rule-1 image delivery.
      *> kb/Work PB989 - ISO 12.3.8.4 GR10 a): the details come from a program definition specified PREVIOUSLY in the
      *> compilation group; a definition that follows the REPOSITORY entry is not one. The callee below is therefore
      *> given a program prototype definition (11.10.2 Format 2) ahead of every other unit (10.6.2 SR1), which
      *> supplies the details under GR10 b) - the same signature as the definition (10.6.2 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB970NEGPTRS IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(8).
       PROCEDURE DIVISION USING L.
       END PROGRAM PB970NEGPTRS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB970NEGPTR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB970NEGPTRS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
           CALL PB970NEGPTRS USING BY CONTENT P
           STOP RUN.
       END PROGRAM PB970NEGPTR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB970NEGPTRS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(8).
       PROCEDURE DIVISION USING L.
           DISPLAY "IN CALLEE"
           GOBACK.
       END PROGRAM PB970NEGPTRS.
*>--- test
*> id: pb640_call_argument_landing_checked_2002
*> rules: [GR-14.2.3-9, GR-14.2.3-10]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB640 - the ACTIVATING element performs the GR9/GR10 argument crossing, so a
      *> BY CONTENT / BY VALUE numeric argument that overflows its formal's description raises
      *> EC-SIZE-TRUNCATION in the CALLER, under the CALLER's checking, before control transfers.
      *>
      *> THE RULE. ISO 14.2.3 GR9 (second branch: a prototyped program, an AS NESTED CALL, a
      *> method or a function) and GR10 both say the linkage record is "allocated by the
      *> activating runtime element during the process of initiating the activation", and both
      *> make the argument the sending operand of - "if the formal parameter is numeric, a
      *> COMPUTE statement without the ROUNDED phrase" - into it. A magnitude the formal cannot
      *> hold is 14.7.5 case 3, "after radix point alignment ... further from zero than permitted
      *> for the associated resultant data item", whose no-SIZE-ERROR-phrase rule 4 states: "if
      *> the result of the arithmetic statement is a value further from zero than permitted for
      *> the associated resultant data item, the EC-SIZE-TRUNCATION exception condition is set to
      *> exist". EC-SIZE-TRUNCATION is Table 13 FATAL, and 14.9.4.4 GR3 g) transfers control to
      *> the called program only "if a fatal exception condition has not been raised" - so the
      *> callee is NOT entered, GR3 h) item 2 runs the activating element's applicable exception
      *> processing statements (this USE declarative), and RESUME AT NEXT STATEMENT continues
      *> after the CALL. Before PB640 the whole crossing ran CALLEE-side, where the caller's
      *> checking state and declaratives are out of scope, so every row below printed the callee's
      *> low-order digits silently.
      *>
      *> EXPECTED VALUES, DERIVED:
      *>  A1/A2 - BIG is 10**30 and the formal is PIC S9(9)V9(9). Aligned at scale 9 the result
      *>    is 10**39, which is further from zero than 18 digit positions permit => case 3 =>
      *>    EC-SIZE-TRUNCATION. BY CONTENT (GR9) and BY VALUE (GR10) are the SAME COMPUTE, so the
      *>    two rows must agree, and neither REF= nor VAL= may print.
      *>  A3 - the in-range control: 123.456 fits PIC S9(9)V9(9) exactly, so the landing raises
      *>    nothing and the callee prints +000000123.456000000.
      *>  A4 - the GR8 control: BY REFERENCE is "as if the formal parameter occupies the same
      *>    storage area as the argument" - no allocated record, no COMPUTE, no size error - and
      *>    the descriptions are identical, so the same characters print.
      *>  A5 - the LITERAL argument arm. 123456789012345678 aligned at scale 2 is
      *>    12345678901234567800, past the 6 digit positions of PIC S9(4)V99 => case 3 =>
      *>    EC-SIZE-TRUNCATION, and SML= does not print.
      *>  FUNCTION EXCEPTION-STATUS is the level-3 name (14.6.13.1.6), blank-padded to its
      *>    declared length.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640CA02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(31) VALUE 1000000000000000000000000000000.
       01 FITS PIC S9(9)V9(9) VALUE 123.456.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       H-P.
           DISPLAY "EC=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "A1"
           CALL "PB640CB02" AS NESTED USING BY CONTENT BIG
           DISPLAY "A2"
           CALL "PB640CC02" AS NESTED USING BY VALUE BIG
           DISPLAY "A3"
           CALL "PB640CB02" AS NESTED USING BY CONTENT FITS
           DISPLAY "A4"
           CALL "PB640CB02" AS NESTED USING BY REFERENCE FITS
           DISPLAY "A5"
           CALL "PB640CD02" AS NESTED USING BY VALUE 123456789012345678
           DISPLAY "A6"
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640CB02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC +9(9).9(9).
       LINKAGE SECTION.
       01 LR PIC S9(9)V9(9).
       PROCEDURE DIVISION USING LR.
       M1.
           MOVE LR TO E1
           DISPLAY "REF=" E1
           GOBACK.
       END PROGRAM PB640CB02.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640CC02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E2 PIC +9(9).9(9).
       LINKAGE SECTION.
       01 LV PIC S9(9)V9(9).
       PROCEDURE DIVISION USING BY VALUE LV.
       M2.
           MOVE LV TO E2
           DISPLAY "VAL=" E2
           GOBACK.
       END PROGRAM PB640CC02.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640CD02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E3 PIC +9(4).99.
       LINKAGE SECTION.
       01 LD PIC S9(4)V99.
       PROCEDURE DIVISION USING BY VALUE LD.
       M3.
           MOVE LD TO E3
           DISPLAY "SML=" E3
           GOBACK.
       END PROGRAM PB640CD02.
       END PROGRAM PB640CA02.
*>--- test
*> id: pb640_call_argument_landing_checked_2014
*> rules: [GR-14.2.3-9, GR-14.2.3-10]
*> accept: [2014]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB640 - the ACTIVATING element performs the GR9/GR10 argument crossing, so a
      *> BY CONTENT / BY VALUE numeric argument that overflows its formal's description raises
      *> EC-SIZE-TRUNCATION in the CALLER, under the CALLER's checking, before control transfers.
      *>
      *> THE RULE. ISO 14.2.3 GR9 (second branch: a prototyped program, an AS NESTED CALL, a
      *> method or a function) and GR10 both say the linkage record is "allocated by the
      *> activating runtime element during the process of initiating the activation", and both
      *> make the argument the sending operand of - "if the formal parameter is numeric, a
      *> COMPUTE statement without the ROUNDED phrase" - into it. A magnitude the formal cannot
      *> hold is 14.7.5 case 3, "after radix point alignment ... further from zero than permitted
      *> for the associated resultant data item", whose no-SIZE-ERROR-phrase rule 4 states: "if
      *> the result of the arithmetic statement is a value further from zero than permitted for
      *> the associated resultant data item, the EC-SIZE-TRUNCATION exception condition is set to
      *> exist". EC-SIZE-TRUNCATION is Table 13 FATAL, and 14.9.4.4 GR3 g) transfers control to
      *> the called program only "if a fatal exception condition has not been raised" - so the
      *> callee is NOT entered, GR3 h) item 2 runs the activating element's applicable exception
      *> processing statements (this USE declarative), and RESUME AT NEXT STATEMENT continues
      *> after the CALL. Before PB640 the whole crossing ran CALLEE-side, where the caller's
      *> checking state and declaratives are out of scope, so every row below printed the callee's
      *> low-order digits silently.
      *>
      *> EXPECTED VALUES, DERIVED:
      *>  A1/A2 - BIG is 10**30 and the formal is PIC S9(9)V9(9). Aligned at scale 9 the result
      *>    is 10**39, which is further from zero than 18 digit positions permit => case 3 =>
      *>    EC-SIZE-TRUNCATION. BY CONTENT (GR9) and BY VALUE (GR10) are the SAME COMPUTE, so the
      *>    two rows must agree, and neither REF= nor VAL= may print.
      *>  A3 - the in-range control: 123.456 fits PIC S9(9)V9(9) exactly, so the landing raises
      *>    nothing and the callee prints +000000123.456000000.
      *>  A4 - the GR8 control: BY REFERENCE is "as if the formal parameter occupies the same
      *>    storage area as the argument" - no allocated record, no COMPUTE, no size error - and
      *>    the descriptions are identical, so the same characters print.
      *>  A5 - the LITERAL argument arm. 123456789012345678 aligned at scale 2 is
      *>    12345678901234567800, past the 6 digit positions of PIC S9(4)V99 => case 3 =>
      *>    EC-SIZE-TRUNCATION, and SML= does not print.
      *>  FUNCTION EXCEPTION-STATUS is the level-3 name (14.6.13.1.6), blank-padded to its
      *>    declared length.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640CA14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(31) VALUE 1000000000000000000000000000000.
       01 FITS PIC S9(9)V9(9) VALUE 123.456.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       H-P.
           DISPLAY "EC=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "A1"
           CALL "PB640CB14" AS NESTED USING BY CONTENT BIG
           DISPLAY "A2"
           CALL "PB640CC14" AS NESTED USING BY VALUE BIG
           DISPLAY "A3"
           CALL "PB640CB14" AS NESTED USING BY CONTENT FITS
           DISPLAY "A4"
           CALL "PB640CB14" AS NESTED USING BY REFERENCE FITS
           DISPLAY "A5"
           CALL "PB640CD14" AS NESTED USING BY VALUE 123456789012345678
           DISPLAY "A6"
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640CB14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC +9(9).9(9).
       LINKAGE SECTION.
       01 LR PIC S9(9)V9(9).
       PROCEDURE DIVISION USING LR.
       M1.
           MOVE LR TO E1
           DISPLAY "REF=" E1
           GOBACK.
       END PROGRAM PB640CB14.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640CC14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E2 PIC +9(9).9(9).
       LINKAGE SECTION.
       01 LV PIC S9(9)V9(9).
       PROCEDURE DIVISION USING BY VALUE LV.
       M2.
           MOVE LV TO E2
           DISPLAY "VAL=" E2
           GOBACK.
       END PROGRAM PB640CC14.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640CD14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E3 PIC +9(4).99.
       LINKAGE SECTION.
       01 LD PIC S9(4)V99.
       PROCEDURE DIVISION USING BY VALUE LD.
       M3.
           MOVE LD TO E3
           DISPLAY "SML=" E3
           GOBACK.
       END PROGRAM PB640CD14.
       END PROGRAM PB640CA14.
*>--- test
*> id: pb640_call_argument_landing_checked_2023
*> rules: [GR-14.2.3-9, GR-14.2.3-10]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB640 - the ACTIVATING element performs the GR9/GR10 argument crossing, so a
      *> BY CONTENT / BY VALUE numeric argument that overflows its formal's description raises
      *> EC-SIZE-TRUNCATION in the CALLER, under the CALLER's checking, before control transfers.
      *>
      *> THE RULE. ISO 14.2.3 GR9 (second branch: a prototyped program, an AS NESTED CALL, a
      *> method or a function) and GR10 both say the linkage record is "allocated by the
      *> activating runtime element during the process of initiating the activation", and both
      *> make the argument the sending operand of - "if the formal parameter is numeric, a
      *> COMPUTE statement without the ROUNDED phrase" - into it. A magnitude the formal cannot
      *> hold is 14.7.5 case 3, "after radix point alignment ... further from zero than permitted
      *> for the associated resultant data item", whose no-SIZE-ERROR-phrase rule 4 states: "if
      *> the result of the arithmetic statement is a value further from zero than permitted for
      *> the associated resultant data item, the EC-SIZE-TRUNCATION exception condition is set to
      *> exist". EC-SIZE-TRUNCATION is Table 13 FATAL, and 14.9.4.4 GR3 g) transfers control to
      *> the called program only "if a fatal exception condition has not been raised" - so the
      *> callee is NOT entered, GR3 h) item 2 runs the activating element's applicable exception
      *> processing statements (this USE declarative), and RESUME AT NEXT STATEMENT continues
      *> after the CALL. Before PB640 the whole crossing ran CALLEE-side, where the caller's
      *> checking state and declaratives are out of scope, so every row below printed the callee's
      *> low-order digits silently.
      *>
      *> EXPECTED VALUES, DERIVED:
      *>  A1/A2 - BIG is 10**30 and the formal is PIC S9(9)V9(9). Aligned at scale 9 the result
      *>    is 10**39, which is further from zero than 18 digit positions permit => case 3 =>
      *>    EC-SIZE-TRUNCATION. BY CONTENT (GR9) and BY VALUE (GR10) are the SAME COMPUTE, so the
      *>    two rows must agree, and neither REF= nor VAL= may print.
      *>  A3 - the in-range control: 123.456 fits PIC S9(9)V9(9) exactly, so the landing raises
      *>    nothing and the callee prints +000000123.456000000.
      *>  A4 - the GR8 control: BY REFERENCE is "as if the formal parameter occupies the same
      *>    storage area as the argument" - no allocated record, no COMPUTE, no size error - and
      *>    the descriptions are identical, so the same characters print.
      *>  A5 - the LITERAL argument arm. 123456789012345678 aligned at scale 2 is
      *>    12345678901234567800, past the 6 digit positions of PIC S9(4)V99 => case 3 =>
      *>    EC-SIZE-TRUNCATION, and SML= does not print.
      *>  FUNCTION EXCEPTION-STATUS is the level-3 name (14.6.13.1.6), blank-padded to its
      *>    declared length.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640CA23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(31) VALUE 1000000000000000000000000000000.
       01 FITS PIC S9(9)V9(9) VALUE 123.456.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       H-P.
           DISPLAY "EC=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "A1"
           CALL "PB640CB23" AS NESTED USING BY CONTENT BIG
           DISPLAY "A2"
           CALL "PB640CC23" AS NESTED USING BY VALUE BIG
           DISPLAY "A3"
           CALL "PB640CB23" AS NESTED USING BY CONTENT FITS
           DISPLAY "A4"
           CALL "PB640CB23" AS NESTED USING BY REFERENCE FITS
           DISPLAY "A5"
           CALL "PB640CD23" AS NESTED USING BY VALUE 123456789012345678
           DISPLAY "A6"
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640CB23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC +9(9).9(9).
       LINKAGE SECTION.
       01 LR PIC S9(9)V9(9).
       PROCEDURE DIVISION USING LR.
       M1.
           MOVE LR TO E1
           DISPLAY "REF=" E1
           GOBACK.
       END PROGRAM PB640CB23.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640CC23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E2 PIC +9(9).9(9).
       LINKAGE SECTION.
       01 LV PIC S9(9)V9(9).
       PROCEDURE DIVISION USING BY VALUE LV.
       M2.
           MOVE LV TO E2
           DISPLAY "VAL=" E2
           GOBACK.
       END PROGRAM PB640CC23.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640CD23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E3 PIC +9(4).99.
       LINKAGE SECTION.
       01 LD PIC S9(4)V99.
       PROCEDURE DIVISION USING BY VALUE LD.
       M3.
           MOVE LD TO E3
           DISPLAY "SML=" E3
           GOBACK.
       END PROGRAM PB640CD23.
       END PROGRAM PB640CA23.
*>--- test
*> id: pb640_invoke_argument_landing_checked_2023
*> rules: [GR-14.2.3-9, GR-14.2.3-10]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB640 - the INVOKE lane of the SAME rule. ISO 14.2.3 GR9's second branch names
      *> "a method" alongside the prototyped/NESTED program, so a BY CONTENT / BY VALUE argument
      *> to a numeric method parameter is "a COMPUTE statement without the ROUNDED phrase" into a
      *> record of the formal's description, performed by the ACTIVATING runtime element -
      *> 14.8.2.3.3 rule 2 a) says the same for conformance: "If the formal parameter is numeric,
      *> the conformance rules are the same as for a COMPUTE statement with the argument as the
      *> sending operand and the corresponding formal parameter as the receiving operand".
      *>
      *> This lane ALREADY landed caller-side, and was the second arm of the defect: the landing
      *> was unconditionally the checking-OFF one, so a magnitude the formal cannot hold - 14.7.5
      *> case 3 - stored its low-order digits with no raise even under >>TURN EC-SIZE CHECKING ON,
      *> where no-phrase rule 4 sets EC-SIZE-TRUNCATION to exist. EC-SIZE-TRUNCATION is Table 13
      *> FATAL, so 14.6.13.1.3 runs the activating element's USE declarative and the method is not
      *> entered; RESUME AT NEXT STATEMENT continues after the INVOKE.
      *>
      *> EXPECTED VALUES, DERIVED:
      *>  B1 - BIG is 10**30 into PIC S9(9)V9(9): aligned at scale 9 the result is 10**39, further
      *>    from zero than 18 digit positions permit => case 3 => EC-SIZE-TRUNCATION, and M= does
      *>    not print.
      *>  B2 - the LITERAL argument arm: 123456789012345678 aligned at scale 2 is
      *>    12345678901234567800, past the 6 digit positions of PIC S9(4)V99 => EC-SIZE-TRUNCATION.
      *>  B3 - the EXPRESSION argument arm: BIG + 0 is the same 10**30 => EC-SIZE-TRUNCATION.
      *>  B4 - the in-range control: 123.456 fits PIC S9(9)V9(9) exactly, so the method runs and
      *>    prints +000000123.456000000.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640IA23.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB640IC23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PB640IC23.
       01 BIG PIC 9(31) VALUE 1000000000000000000000000000000.
       01 FITS PIC S9(9)V9(9) VALUE 123.456.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       H-P.
           DISPLAY "EC=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE PB640IC23 "NEW" RETURNING OBJ
           DISPLAY "B1"
           INVOKE OBJ "WIDE" USING BY CONTENT BIG
           DISPLAY "B2"
           INVOKE OBJ "SMALL" USING BY CONTENT 123456789012345678
           DISPLAY "B3"
           INVOKE OBJ "WIDE" USING BY CONTENT (BIG + 0)
           DISPLAY "B4"
           INVOKE OBJ "WIDE" USING BY CONTENT FITS
           DISPLAY "B5"
           STOP RUN.
       END PROGRAM PB640IA23.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB640IC23 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WIDE.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E1 PIC +9(9).9(9).
       LINKAGE SECTION.
       01 LW PIC S9(9)V9(9).
       PROCEDURE DIVISION USING LW.
       M1.
           MOVE LW TO E1
           DISPLAY "M=" E1.
       END METHOD WIDE.
       METHOD-ID. SMALL.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E2 PIC +9(4).99.
       LINKAGE SECTION.
       01 LS PIC S9(4)V99.
       PROCEDURE DIVISION USING LS.
       M2.
           MOVE LS TO E2
           DISPLAY "S=" E2.
       END METHOD SMALL.
       END OBJECT.
       END CLASS PB640IC23.
*>--- test
*> id: pb663_linkage_managed_formal_carrier
*> rules: [GR-14.2.3-9, GR-14.2.3-10]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.2.3 GR8 / GR10 + §2023:14.8.2.3.2 — a LINKAGE formal of class
      *> POINTER or class OBJECT-REFERENCE is carried by ITS OWN class's
      *> carrier, exactly as a numeric formal is (kb/Work PB663).
      *> GR8: "If the argument is passed by reference, the activated
      *> runtime element operates as if the formal parameter occupies the
      *> same storage area as the argument" — so a BY REFERENCE pointer
      *> formal IS the caller's pointer, and a SET through it is visible
      *> to the activator at activation end.
      *> GR10, BY VALUE: the allocated record is filled by "a SET
      *> statement" when "the formal parameter is of class object or
      *> pointer" — a DETACHED copy, so the callee's SET never reaches
      *> the caller.
      *> §2023:14.8.2.3.2: "If either the argument or the formal parameter is
      *> of class pointer, the corresponding formal parameter or argument
      *> shall be of class pointer and the corresponding items shall be
      *> of the same category" — the two sides carry the same shape, so
      *> the crossing needs no conversion at all.
      *> §2023:14.9.4.3 SR10 bars a FORMAT 1 CALL from passing such an item BY
      *> REFERENCE, so every activation here is Format 2 (AS NESTED) —
      *> which is exactly why this crossing had no arm for so long.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB663MAINP10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-AREA  PIC X(4) VALUE "ABCD".
       01 W-PTR   USAGE POINTER.
       01 W-PPTR  USAGE PROGRAM-POINTER.
       01 W-OREF  USAGE OBJECT REFERENCE.
       01 V-4 BASED PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
      *> BY REFERENCE, NULL: the formal sees the caller's NULL pointer.
           SET W-PTR TO NULL.
           CALL "PB663SUBP10" AS NESTED USING BY REFERENCE W-PTR.
      *> BY REFERENCE, a real address: the formal dereferences the
      *> caller's own storage (§2023:14.2.3 GR8 — the same storage area).
           SET W-PTR TO ADDRESS OF W-AREA.
           CALL "PB663SUBP10" AS NESTED USING BY REFERENCE W-PTR.
      *> The callee SET the formal to NULL under BY REFERENCE, so GR8
      *> makes that store the CALLER's (the storage is shared).
           IF W-PTR = NULL
               DISPLAY "AFTER-REF=NULL"
           ELSE
               DISPLAY "AFTER-REF=SET"
           END-IF.
      *> BY CONTENT: GR9's second branch allocates "a data item with the
      *> same description ... as the formal parameter", fills it — "if
      *> the formal parameter is of class index, object, or pointer, a
      *> SET statement" — and then treats it "as if it were the argument
      *> and it were passed by reference". So the callee's SET reaches
      *> the ALLOCATED record, never the caller's storage.
           SET W-PTR TO ADDRESS OF W-AREA.
           CALL "PB663SUBP10" AS NESTED USING BY CONTENT W-PTR.
           IF W-PTR = NULL
               DISPLAY "AFTER-CON=NULL"
           ELSE
               DISPLAY "AFTER-CON=SET"
           END-IF.
      *> BY VALUE: GR10's detached record — the callee's SET TO NULL
      *> must NOT reach the caller's pointer.
           SET W-PTR TO ADDRESS OF W-AREA.
           CALL "PB663SUBVP10" AS NESTED USING BY VALUE W-PTR.
           IF W-PTR = NULL
               DISPLAY "AFTER-VAL=NULL"
           ELSE
               DISPLAY "AFTER-VAL=SET"
           END-IF.
      *> FORMAT 1 BY CONTENT. §2023:14.9.4.3 SR10 bars only the BY REFERENCE
      *> phrase, so an ordinary Format-1 CALL may pass a class-pointer
      *> item BY CONTENT — and that takes GR9's FIRST branch ("no
      *> program-specifier ... and no NESTED phrase"), where the
      *> allocated record is "of the same length as the argument" and
      *> "that argument is moved to this allocated record without
      *> conversion", which for a managed reference IS the reference
      *> copy. The activator's pointer must survive the callee's SET.
           SET W-PTR TO ADDRESS OF W-AREA.
           CALL "PB663F1SUBP10" USING BY CONTENT W-PTR.
           IF W-PTR = NULL
               DISPLAY "AFTER-F1C=NULL"
           ELSE
               DISPLAY "AFTER-F1C=SET"
           END-IF.
      *> A PROGRAM-POINTER formal: the address crosses, and the CALL
      *> through the formal reaches the addressed program (§2023:8.4.3.13
      *> GR1 — SET ... TO ENTRY; §2023:14.9.4 Format 1 identifier-1).
           SET W-PPTR TO ENTRY "PB663TGTP10".
           CALL "PB663PPSUBP10" AS NESTED USING BY REFERENCE W-PPTR.
      *> An OBJECT REFERENCE formal: its initial state is NULL
      *> (§2023:13.18.63) and it crosses as the reference, not an image.
           CALL "PB663ORSUBP10" AS NESTED USING BY REFERENCE W-OREF.
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB663SUBP10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V-IN BASED PIC X(4).
       LINKAGE SECTION.
       01 L-PTR USAGE POINTER.
       PROCEDURE DIVISION USING BY REFERENCE L-PTR.
       SUBMAIN.
           IF L-PTR = NULL
               DISPLAY "REF=NULL"
           ELSE
               SET ADDRESS OF V-IN TO L-PTR
               DISPLAY "REF=" V-IN
           END-IF.
           SET L-PTR TO NULL.
           GOBACK.
       END PROGRAM PB663SUBP10.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB663SUBVP10.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-VPTR USAGE POINTER.
       PROCEDURE DIVISION USING BY VALUE L-VPTR.
       SUBVMAIN.
           IF L-VPTR = NULL
               DISPLAY "VAL=NULL"
           ELSE
               DISPLAY "VAL=SET"
           END-IF.
           SET L-VPTR TO NULL.
           GOBACK.
       END PROGRAM PB663SUBVP10.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB663PPSUBP10.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-PPTR USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING BY REFERENCE L-PPTR.
       PPSUBMAIN.
           IF L-PPTR = NULL
               DISPLAY "PP=NULL"
           ELSE
               DISPLAY "PP=SET"
           END-IF.
           CALL L-PPTR.
           GOBACK.
       END PROGRAM PB663PPSUBP10.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB663ORSUBP10.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-OREF USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING BY REFERENCE L-OREF.
       ORSUBMAIN.
           IF L-OREF = NULL
               DISPLAY "OR=NULL"
           ELSE
               DISPLAY "OR=SET"
           END-IF.
           GOBACK.
       END PROGRAM PB663ORSUBP10.
       END PROGRAM PB663MAINP10.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB663F1SUBP10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V-F1 BASED PIC X(4).
       LINKAGE SECTION.
       01 L-F1 USAGE POINTER.
       PROCEDURE DIVISION USING L-F1.
       F1SUBMAIN.
           IF L-F1 = NULL
               DISPLAY "F1C=NULL"
           ELSE
               SET ADDRESS OF V-F1 TO L-F1
               DISPLAY "F1C=" V-F1
           END-IF.
           SET L-F1 TO NULL.
           GOBACK.
       END PROGRAM PB663F1SUBP10.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB663TGTP10.
       PROCEDURE DIVISION.
       TGTMAIN.
           DISPLAY "TGT-RAN".
           GOBACK.
       END PROGRAM PB663TGTP10.
