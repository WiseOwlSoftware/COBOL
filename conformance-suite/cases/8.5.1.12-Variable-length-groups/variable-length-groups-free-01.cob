*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb204-nested-vlg-table-correspondence
*> rules: [GR-8.5.1.12.1-1]
*> portable: unverified
*>---
*> ISO 8.5.1.12.1 RULE 1 / 8.5.1.12.2 sentence 2 - the first of the three compatibility conditions
*> (kb/Work PB204). "For each dynamic-capacity table in either group there is a corresponding table in the
*> other group", and "two tables correspond if AT LEAST ONE OF THEM IS A DYNAMIC-CAPACITY TABLE and they
*> occupy the same relative byte positions within their groups". VT is a dynamic-capacity table at relative
*> byte position 2; LQ at that position is not a table at all, so no correspondence exists and 14.8.2.2
*> refuses the crossing. Rule 1's own witness, distinct from rule 2's (pb204-nested-vlg-element-width, where
*> the tables DO correspond and fail to MATCH) and rule 3's (pb204-nested-vlg-position).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB204N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VG.
          05 VF PIC X(2).
          05 VT OCCURS DYNAMIC CAPACITY IN VC FROM 1.
             10 VT-N PIC 9(2).
             10 VT-A PIC X.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB204N4S" AS NESTED USING VG
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB204N4S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LVG.
          05 LF PIC X(2).
          05 LQ PIC X(3).
       PROCEDURE DIVISION USING LVG.
       S1.
           CONTINUE.
       END PROGRAM PB204N4S.
       END PROGRAM PB204N4.
*>--- test
*> id: pb2689-dynamic-table-inside-shorter-group
*> rules: [GR-8.5.1.12.1-1]
*> portable: unverified
*>---
      *> kb/Work PB2689 (sibling arm) - a dynamic-capacity table that starts
      *> INSIDE the shorter group is not "beyond the last character of the
      *> shorter group" (ISO 8.5.1.12.2), so the latitude of a space-filled
      *> counterpart does not apply: T2 starts at relative byte position 2,
      *> where G1 has only the fixed item X1, so G1 has no corresponding table
      *> and the groups are not compatible (ISO 8.5.1.12.1 rule 1). The walk
      *> used to stop checking positions once G1's atoms were spent and
      *> accepted this MOVE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2689TAIL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 X1 PIC X(5).
       01 G2.
          05 Y2 PIC X(2).
          05 T2 PIC X OCCURS DYNAMIC CAPACITY IN C2 FROM 1.
       PROCEDURE DIVISION.
       MAIN.
           MOVE G2 TO G1
           DISPLAY "G1=[" G1 "]"
           STOP RUN.
*>--- test
*> id: pb204_vlg_boundary
*> rules: [GR-8.5.1.12.1-1, GR-8.5.1.12.1-2, GR-8.5.1.12.1-3, SR-14.9.4.3-25]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB204 - A VARIABLE-LENGTH GROUP ACROSS A FORMAT-2 CALL BOUNDARY.
      *>
      *> 14.9.4.3 SR25: "The rules for conformance specified in 14.8.2, Parameters and 14.8.3, Returning
      *> items apply." 14.8.2.2: "If either the formal parameter or the argument is a variable length group,
      *> the formal parameter and the argument shall be compatible, as described in 8.5.1.12, Variable-length
      *> groups." 14.8.3.2 says the same of a RETURNING pair. SR12's flat prohibition - "Identifier-2 shall
      *> not reference a variable-length group" - is FORMAT 1's rule and reaches neither AS NESTED nor INVOKE.
      *> So this program is conforming source, and it used to draw COBOL1688 at compile time.
      *>
      *> LEG 1 IS THE POSITIONAL-CORRESPONDENCE PROOF. LVG's fixed prefix is split 1+2 where VG's is one
      *> X(3) entry: 8.5.1.12.2 defines correspondence over RELATIVE BYTE POSITIONS, not over the declaration
      *> tree, so the two groups are compatible and the crossing must line the members up by position. Both
      *> dynamic-length items start at relative byte position 9 (3 prefix + one 3-byte element for the
      *> dynamic-capacity table - 8.5.1.12.3: a matched dynamic-capacity table "is considered to be the length
      *> of a single element", and dynamic-length items "are considered to be of zero length"), and both
      *> tables occupy position 3 with 3-byte elements, so 8.5.1.12.3's matching rule holds.
      *>
      *> EXPECTED VALUES, DERIVED:
      *>   A1 - VT opens at FROM 1 and MOVE ... TO VT-N(2) grows it to 2 (8.5.1.9.3). DISPLAY of a
      *>        variable-length group is the A.1 item 57 documented format (14.9.11.4 GR7): the members'
      *>        images in declaration order, each dynamic member at its CURRENT extent =
      *>        abc + 11p + 22q + wxyz + XY.
      *>   S1 - the crossing carries the fixed run "abc"+"XY" and the components ["11p22q", "wxyz"], so
      *>        LP1/LP2/LS take a/bc/XY by position and LT/LD take the components whole.
      *>   A2 - 14.2.3 GR8 makes the callee's stores visible to the caller: VP/VS come back from LP1+LP2/LS
      *>        (Zbc/QQ), VT at its GROWN capacity 3 and VD as the callee left it.
      *>   A3 - 14.2.3 GR9: BY CONTENT operates on a copy allocated by the ACTIVATING element, so S2's stores
      *>        reach nothing of the caller's and A3 = A2 exactly.
      *>   A4 - 14.8.3.2 / 14.2.3 GR7: the returning item's value transfers to the activating element's
      *>        RETURNING identifier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB204VLB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-C PIC 9.
       01 VG.
          05 VP PIC X(3).
          05 VT OCCURS DYNAMIC CAPACITY IN VC FROM 1.
             10 VT-N PIC 9(2).
             10 VT-A PIC X.
          05 VD PIC X DYNAMIC LENGTH.
          05 VS PIC X(2).
       01 RG.
          05 RP PIC X(3).
          05 RDYN PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "abc" TO VP
           MOVE 11 TO VT-N(1)
           MOVE "p" TO VT-A(1)
           MOVE 22 TO VT-N(2)
           MOVE "q" TO VT-A(2)
           MOVE "wxyz" TO VD
           MOVE "XY" TO VS
           MOVE VC TO WS-C
           DISPLAY "A1=" WS-C " [" VG "]"
           CALL "PB204S1" AS NESTED USING VG
           MOVE VC TO WS-C
           DISPLAY "A2=" WS-C " [" VG "]"
           CALL "PB204S2" AS NESTED USING BY CONTENT VG
           MOVE VC TO WS-C
           DISPLAY "A3=" WS-C " [" VG "]"
           CALL "PB204S3" AS NESTED RETURNING RG
           DISPLAY "A4=[" RP "][" RDYN "]"
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB204S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LVG.
          05 LP1 PIC X.
          05 LP2 PIC X(2).
          05 LT OCCURS DYNAMIC CAPACITY IN LC FROM 1.
             10 LT-N PIC 9(2).
             10 LT-A PIC X.
          05 LD PIC X DYNAMIC LENGTH.
          05 LS PIC X(2).
       PROCEDURE DIVISION USING LVG.
       S1.
           DISPLAY "S1=[" LP1 "][" LP2 "][" LT-N(1) LT-A(1) "][" LT-N(2) LT-A(2)
               "][" LD "][" LS "]"
           MOVE "Z" TO LP1
           MOVE 33 TO LT-N(3)
           MOVE "r" TO LT-A(3)
           MOVE "uv" TO LD
           MOVE "QQ" TO LS
           GOBACK.
       END PROGRAM PB204S1.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB204S2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 CVG.
          05 CP PIC X(3).
          05 CT OCCURS DYNAMIC CAPACITY IN CC FROM 1.
             10 CT-N PIC 9(2).
             10 CT-A PIC X.
          05 CD PIC X DYNAMIC LENGTH.
          05 CS PIC X(2).
       PROCEDURE DIVISION USING CVG.
       S2.
           DISPLAY "S2=[" CP "][" CD "][" CS "]"
           MOVE "###" TO CP
           MOVE "!!" TO CS
           MOVE "gone" TO CD
           GOBACK.
       END PROGRAM PB204S2.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB204S3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 SR.
          05 SP PIC X(3).
          05 SDYN PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION RETURNING SR.
       S3.
           MOVE "RET" TO SP
           MOVE "delivered" TO SDYN
           GOBACK.
       END PROGRAM PB204S3.
       END PROGRAM PB204VLB.
*>--- test
*> id: pb204-nested-vlg-element-width
*> rules: [GR-8.5.1.12.1-2]
*> portable: unverified
*>---
*> ISO 8.5.1.12.3, MATCHING - the second half of the compatibility relation (kb/Work PB204). Corresponding
*> tables "match when the byte length of their elements is equal and their elements are compatible". Both
*> dynamic-capacity tables here occupy relative byte position 2, so 8.5.1.12.2 makes them CORRESPOND; their
*> elements are 3 and 4 bytes, so they do not MATCH, and 8.5.1.12.1 rule 2 fails. 14.8.2.2 therefore refuses
*> the crossing. (Element byte length is exactly what the receiving side divides by to recover the capacity,
*> so an unequal pair is not a technicality - it is the fact that makes the crossing recoverable.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB204N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VG.
          05 VF PIC X(2).
          05 VT OCCURS DYNAMIC CAPACITY IN VC FROM 1.
             10 VT-N PIC 9(2).
             10 VT-A PIC X.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB204N2S" AS NESTED USING VG
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB204N2S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LVG.
          05 LF PIC X(2).
          05 LT OCCURS DYNAMIC CAPACITY IN LC FROM 1.
             10 LT-N PIC 9(2).
             10 LT-A PIC X(2).
       PROCEDURE DIVISION USING LVG.
       S1.
           CONTINUE.
       END PROGRAM PB204N2S.
       END PROGRAM PB204N2.
*>--- test
*> id: pb204_vlg_invoke
*> rules: [GR-8.5.1.12.1-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB204 - A VARIABLE-LENGTH GROUP ACROSS AN INVOKE BOUNDARY, both directions.
      *>
      *> 14.9.23.3 (INVOKE syntax rules) contains NO prohibition on a variable-length group operand - the one
      *> that exists, 14.9.4.3 SR12, is CALL FORMAT 1's and names identifier-2 only. What governs an INVOKE
      *> argument is 14.8.2.2: "If either the formal parameter or the argument is a variable length group, the
      *> formal parameter and the argument shall be compatible, as described in 8.5.1.12, Variable-length
      *> groups", and what governs the result is 14.8.3.2's identical sentence over the RETURNING pair. Both
      *> legs here are conforming source; both used to draw COBOL1688 at bind, and a method merely
      *> DECLARING such a formal used to emit the Tier-C loud in a body nobody could invoke.
      *>
      *> THE ARGUMENT'S PREFIX IS SPLIT 2+1 AGAINST THE FORMAL'S X(3) so the crossing is proved to line up by
      *> RELATIVE BYTE POSITION (8.5.1.12.2) rather than by member name or member count.
      *>
      *> EXPECTED VALUES, DERIVED:
      *>   M1 - the argument's fixed run is GP1+GP2 = "PF"+"X" and its dynamic component is GD, so the
      *>        formal's LGP takes "PFX" whole and LGD takes "abcde".
      *>   H1 - 14.9.23.4 GR8 delivers the returning item to identifier-4: the method built "RET"/"vwxyz".
      *>   G1 - 14.2.3 GR8: the method's store into its BY REFERENCE formal is visible in the argument.
      *>        LGP := "ZZZ" splices back across GP1 (2 positions) and GP2 (1), so GP1="ZZ" and GP2="Z";
      *>        LGD := "uv" replaces GD's whole current content.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB204VIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB204C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB204C.
       01 G.
          05 GP1 PIC X(2).
          05 GP2 PIC X.
          05 GD PIC X DYNAMIC LENGTH.
       01 H.
          05 HP PIC X(3).
          05 HD PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB204C "NEW" RETURNING O
           MOVE "PF" TO GP1
           MOVE "X" TO GP2
           MOVE "abcde" TO GD
           INVOKE O "XFER" USING G RETURNING H
           DISPLAY "H1=[" HP "][" HD "]"
           DISPLAY "G1=[" GP1 "][" GP2 "][" GD "]"
           GOBACK.
       END PROGRAM PB204VIN.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB204C INHERITS FROM BASE.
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
          05 LGP PIC X(3).
          05 LGD PIC X DYNAMIC LENGTH.
       01 LH.
          05 LHP PIC X(3).
          05 LHD PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION USING LG RETURNING LH.
       MAIN-P.
           DISPLAY "M1=[" LGP "][" LGD "]"
           MOVE "RET" TO LHP
           MOVE "vwxyz" TO LHD
           MOVE "ZZZ" TO LGP
           MOVE "uv" TO LGD.
       END METHOD XFER.

       END OBJECT.
       END CLASS PB204C.
*>--- test
*> id: pb204-nested-returning-incompatible
*> rules: [GR-8.5.1.12.1-3, SR-13.7.3-3, SR-14.9.4.3-25]
*> portable: unverified
*>---
*> ISO 14.9.4.3 SR25 -> 14.8.3.2, THE RETURNING HALF (kb/Work PB204; COBOL1736's witness). SR25 makes
*> "the rules for conformance specified in 14.8.2, Parameters and 14.8.3, Returning items" apply to a
*> Format-2 CALL, and 14.8.3.2 says: "If either the sending or the receiving operand is a variable length
*> group, the sending operand and the receiving operand shall be compatible, as described in 8.5.1.12."
*> The callee's returning item puts its dynamic-length member at relative byte position 2 and the CALL's
*> RETURNING identifier puts its own at 3, so 8.5.1.12.2 finds no correspondence. Before PB204 NO 14.8.3
*> conformance check existed for an AS NESTED call at all - the pair simply reached the emitter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB204N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RG.
          05 RP PIC X(3).
          05 RQ PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB204N3S" AS NESTED RETURNING RG
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB204N3S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 SG.
          05 SP PIC X(2).
          05 SQ PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION RETURNING SG.
       S1.
           CONTINUE.
       END PROGRAM PB204N3S.
       END PROGRAM PB204N3.
*>--- test
*> id: pb204-nested-vlg-position
*> rules: [GR-8.5.1.12.1-3, SR-14.9.4.3-25]
*> portable: unverified
*>---
*> ISO 8.5.1.12.2, POSITIONAL CORRESPONDENCE - the NEGATIVE side of kb/Work PB204. 14.8.2.2 admits a
*> variable-length group across a Format-2 CALL only when the two sides are COMPATIBLE "as described in
*> 8.5.1.12", and 8.5.1.12.1 rule 3 requires that "for each dynamic-length elementary item in either group
*> there is a corresponding dynamic-length elementary item in the other group", correspondence being
*> "start at the same relative byte positions within their groups" (8.5.1.12.2).
*> VD starts at relative byte position 3 and LD at 4, so the groups are NOT compatible and the CALL is
*> rejected. The WITNESS matters: with the compatibility relation absent, EVERY such CALL was rejected and
*> a fixture could not tell an implemented rule from a blanket refusal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB204N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VG.
          05 VF PIC X(3).
          05 VD PIC X DYNAMIC LENGTH.
          05 VT PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB204N1S" AS NESTED USING VG
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB204N1S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LVG.
          05 LF PIC X(4).
          05 LD PIC X DYNAMIC LENGTH.
          05 LT PIC X.
       PROCEDURE DIVISION USING LVG.
       S1.
           CONTINUE.
       END PROGRAM PB204N1S.
       END PROGRAM PB204N1.
