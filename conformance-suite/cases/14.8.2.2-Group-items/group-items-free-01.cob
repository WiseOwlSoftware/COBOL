*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: w61b-pb1166-group-kind-pairing
*> rules: [SR-14.8.2.2-1, GR-14.8.2.3.2-L2.2, GR-14.8.3.3-L3.2, GR-14.8.3.3-L3.3]
*> portable: unverified
*>---
      *> kb/Work PB1166 - the group-kind half of the CALL AS NESTED lane
      *> (§2023:14.8.2.2 / §2023:14.8.3.2 through §2023:14.9.4.3 SR25), the REJECT half.
      *>   cite.py --check 14.8.2.1 "A bit group or national group is
      *>     treated as an elementary item"                        OK NOTE
      *>   cite.py --check 14.8.2.2 "shall be an alphanumeric group item or
      *>     an elementary item of category alphanumeric"           OK 1)
      *> A national group is treated as an ELEMENTARY national item, so it
      *> is not the alphanumeric group rule 1 pairs with an alphanumeric
      *> group of equal width (NG); and the elementary side of an
      *> alphanumeric-group pairing must be of CATEGORY alphanumeric, which
      *> PIC A(4) (alphabetic) is not (AL). Both are COBOL1736.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W61BNEGGK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GN GROUP-USAGE NATIONAL.
          05 GN1 PIC N(2).
       01 GA.
          05 GA1 PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           CALL "W61BNGA" AS NESTED USING GN
           CALL "W61BNAL" AS NESTED USING GA
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W61BNGA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PG.
          05 PG1 PIC X(4).
       PROCEDURE DIVISION USING PG.
       P.
           GOBACK.
       END PROGRAM W61BNGA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W61BNAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PA PIC A(4).
       PROCEDURE DIVISION USING PA.
       P.
           GOBACK.
       END PROGRAM W61BNAL.
       END PROGRAM W61BNEGGK.
*>--- test
*> id: pb2690-fixed-group-vlg-element-tables-below-2014
*> rules: [SR-14.8.2.2-2]
*> portable: unverified
*>---
      *> kb/Work PB2690 - a fixed-length group meets a dynamic-capacity table
      *> of variable-length elements across a CALL (ISO 14.8.2.2 2) with
      *> 8.5.1.12.1 and 8.5.1.12.3), but the OCCURS DYNAMIC CAPACITY clause is
      *> a COBOL-2014 addition (ISO 8.5.1.9), so below 2014 the formal's
      *> description is refused by the edition gate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2690NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FA.
          05 FH PIC X VALUE "h".
          05 TF OCCURS 2.
             10 DF PIC X.
             10 FI PIC X OCCURS 2.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB2690SR" AS NESTED USING BY REFERENCE FA
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2690SR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 LH PIC X.
          05 TL OCCURS DYNAMIC CAPACITY IN CL FROM 1.
             10 DL PIC X.
             10 IL PIC X OCCURS DYNAMIC CAPACITY IN CIL FROM 1.
       PROCEDURE DIVISION USING L.
           GOBACK.
       END PROGRAM PB2690SR.
       END PROGRAM PB2690NEG.
*>--- test
*> id: pb427-strong-group-argument-not-same-type
*> rules: [SR-14.8.2.2-2]
*> portable: unverified
*>---
*> ISO 1989:2023 14.8.2.2, the sentence after rules 1 and 2 and qualified by neither of them: "If either
*> the formal parameter or the corresponding argument is a strongly-typed group item, both shall be of
*> the same type."  14.8.3.2 states the same sentence over a RETURNING pair and 9.3.8.2.3 rule 7 over an
*> interface pair; 8.5.1.12.1 says it once more from the other side -- "Two fixed-length groups are
*> always compatible, unless they are strongly typed and have different type definitions."
*> PLAING is an ordinary alphanumeric group of four bytes and LF is a strongly-typed group of four bytes,
*> so every LENGTH-based conformance test the boundary applies is satisfied and only the strongly-typed
*> sentence refuses the crossing.  Before kb/Work PB427 that sentence was implemented NOWHERE: this
*> program compiled and ran, handing a strongly-typed formal an argument of no type at all -- the
*> activation-boundary form of the same integrity breach 8.5.3.3 exists to prevent.
*> 85 is not listed: TYPEDEF STRONG is a 2002 introduction (13.18.58).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB427ARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PLAING.
          05 PA PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "WXYZ" TO PA
           CALL "PB427ARGIN" AS NESTED USING PLAING
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB427ARGIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CT-T IS TYPEDEF STRONG.
          05 CA PIC X(4).
       LINKAGE SECTION.
       01 LF TYPE CT-T.
       PROCEDURE DIVISION USING LF.
       CMAIN.
           DISPLAY "CA=" CA OF LF
           GOBACK.
       END PROGRAM PB427ARGIN.
       END PROGRAM PB427ARG.
*>--- test
*> id: pb878_invoke_content_move_rules
*> rules: [SR-14.8.2.2-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 1989:2023 14.8.2.3.3 rule 2d: "Otherwise, the conformance rules are the same as for a MOVE
      *> statement with the argument as the sending operand and the corresponding formal parameter as the
      *> receiving operand." kb/Work PB878 routed this screen through the ONE 14.9.25.3 validity chain; this
      *> golden pins the crossings the chain ADMITS, with values computed from the MOVE rules:
      *>   1. PIC 9(4) VALUE 42 -> PIC X(4): Table 16 numeric-integer row, alphanumeric column "Yes";
      *>      14.9.25.4 GR6 a) "alignment and any necessary space filling shall take place as defined in
      *>      14.6.8" - the four digit characters fill the four positions -> "0042".
      *>   2. an alphanumeric GROUP "AB" + 9(2) 07 -> PIC X(4): 14.9.25.4 GR4, "treated exactly as if it
      *>      were an alphanumeric to alphanumeric elementary move, except that there is no conversion of
      *>      data" -> "AB07".
      *>   3. PIC X(3) "XYZ" -> a PIC X(4) formal: alphanumeric -> alphanumeric, space-filled on the
      *>      right (14.9.25.4 GR6 a) -> "XYZ ".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB878POO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB878PC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB878PC.
       01 N4 PIC 9(4) VALUE 42.
       01 GRP.
          05 GA PIC X(2) VALUE "AB".
          05 GN PIC 9(2) VALUE 7.
       01 X3 PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB878PC "NEW" RETURNING O.
           INVOKE O "TAKE" USING BY CONTENT N4.
           INVOKE O "TAKE" USING BY CONTENT GRP.
           INVOKE O "TAKE" USING BY CONTENT X3.
           GOBACK.
       END PROGRAM PB878POO.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB878PC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-X PIC X(4).
       PROCEDURE DIVISION USING LK-X.
       MAIN.
           DISPLAY "LK-X=[" LK-X "]".
       END METHOD TAKE.
       END OBJECT.
       END CLASS PB878PC.
*>--- test
*> id: pb965-fixed-table-off-position
*> rules: [SR-14.8.2.2-2]
*> portable: unverified
*>---
      *> ISO 1989:2023 14.8.2.2: "If either the formal parameter or the argument is a variable length group,
      *> the formal parameter and the argument shall be compatible, as described in 8.5.1.12". 8.5.1.12.1
      *> rule 1 requires that "for each dynamic-capacity table in either group there is a corresponding table
      *> in the other", and 8.5.1.12.2 makes tables correspond only when "they occupy the same relative byte
      *> positions within their groups". SG's table ST starts at relative position 3; the formal's dynamic
      *> table L1 starts at position 2, opposite a plain byte of S1. The pair is NOT compatible, so the
      *> AS NESTED CALL is rejected at compile time - the counterpart of the compatible pair that
      *> 2014/pb965_fixed_group_vlg_boundary proves crosses correctly (kb/Work PB965).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SG.
          05 S1 PIC X(3) VALUE "CDE".
          05 ST PIC X OCCURS 3 VALUE "T".
          05 S3 PIC X(2) VALUE "EF".
       PROCEDURE DIVISION.
           CALL "PB965NS" AS NESTED USING SG
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965NS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG.
          05 L0 PIC X(2).
          05 L1 PIC X OCCURS DYNAMIC CAPACITY IN LCAP.
          05 L3 PIC X(2).
       PROCEDURE DIVISION USING LG.
           GOBACK.
       END PROGRAM PB965NS.
       END PROGRAM PB965NEG.
*>--- test
*> id: pb965-vlg-into-larger-fixed-formal
*> rules: [SR-14.8.2.2-2]
*> portable: unverified
*>---
      *> ISO 1989:2023 14.8.2.2 rule 1: if the argument is passed by reference, "the formal parameter shall be
      *> described with the same number or a smaller number of bytes as the corresponding argument". The fixed
      *> formal LF is an alphanumeric group item (3.11), so the rule binds the pair, and 8.5.1.12.3 sets the
      *> lengths it compares: "For purposes of determining compatibility, the dynamic-capacity table is
      *> considered to be the same length as the corresponding table". VG therefore counts 2+3+2 = 7 and LF
      *> counts 2+3+2+3 = 10 - the formal is LARGER, so the AS NESTED CALL is rejected (COBOL1688). The
      *> counterpart of 2014/pb965_vlg_into_fixed_boundary, whose 7-against-7 pair is admitted (kb/Work PB965).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965NL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VG.
          05 V1 PIC X(2).
          05 VT PIC X OCCURS DYNAMIC CAPACITY IN VCAP.
          05 V3 PIC X(2).
       PROCEDURE DIVISION.
           CALL "PB965NM" AS NESTED USING VG
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965NM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LF.
          05 L1 PIC X(2).
          05 LT PIC X OCCURS 3.
          05 L3 PIC X(2).
          05 L4 PIC X(3).
       PROCEDURE DIVISION USING LF.
           GOBACK.
       END PROGRAM PB965NM.
       END PROGRAM PB965NL.
*>--- test
*> id: pb965_odo_group_argument_length
*> rules: [SR-14.8.2.2-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB965 (finisher) - AN OCCURS DEPENDING GROUP ARGUMENT: MAXIMUM LENGTH BY REFERENCE, CURRENT
      *> LENGTH BY CONTENT, at the CALL and at the INVOKE.
      *>
      *> 14.8.2.2: "For an argument or formal parameter that is described as an occurs-depending group item
      *> passed by reference, the maximum length is used. For an occurs-depending group item passed by content,
      *> the length of the argument is determined by the rules of the OCCURS clause for a sending data item" -
      *> 13.18.38.4 GR8's current-count part. The compiler sent the MAXIMUM image BY CONTENT too, so the
      *> formal saw all five occurrences while N said two.
      *>
      *> EXPECTED VALUES, DERIVED (OG = ab + OT with N = 2 of 5, storage "abcdefg"):
      *>   R  - BY REFERENCE, the maximum length: [abcdefg].
      *>   C  - BY CONTENT, the sending length 2 + 2 = 4, moved into X(7) (14.8.2.2 rule 2): [abcd   ].
      *>   M  - the INVOKE twins: BY CONTENT [abcd   ], BY REFERENCE [abcdefg].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965OD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB965OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB965OK.
       01 N PIC 9 VALUE 2.
       01 OG.
          05 O1 PIC X(2) VALUE "ab".
          05 OT PIC X OCCURS 1 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 5 TO N
           MOVE "cdefg" TO OG(3:5)
           MOVE 2 TO N
           CALL "PB965OR" USING BY REFERENCE OG
           CALL "PB965OC" USING BY CONTENT OG
           INVOKE PB965OK "NEW" RETURNING O
           INVOKE O "M" USING BY CONTENT OG
           INVOKE O "M" USING BY REFERENCE OG
           GOBACK.
       END PROGRAM PB965OD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965OR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC X(7).
       PROCEDURE DIVISION USING LR.
           DISPLAY "R=[" LR "]"
           GOBACK.
       END PROGRAM PB965OR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965OC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LC PIC X(7).
       PROCEDURE DIVISION USING LC.
           DISPLAY "C=[" LC "]"
           GOBACK.
       END PROGRAM PB965OC.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB965OK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LM.
          05 LM1 PIC X(7).
       PROCEDURE DIVISION USING LM.
       MAIN-P.
           DISPLAY "M=[" LM "]".
       END METHOD M.
       END OBJECT.
       END CLASS PB965OK.
*>--- test
*> id: pb427_same_type_by_position
*> rules: [SR-14.8.2.2-2, SR-14.9.25.3-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 8.5.3.1 -- "Two typed items are of the same type when:
      *>   - The items are described with TYPE clauses that reference equivalent type declarations; or
      *>   - The items are described as subordinate items in equivalent type declarations, starting at
      *>     the same relative byte pr bit position and having the same length in bytes or bits."
      *> (the "pr" is the transcription's OCR slip for "or"; quoted verbatim so the cite check is honest)
      *> and "Two type declarations are considered equivalent when they have the same type-name, both have
      *> the same presence or absence of the EXTERNAL clause and the STRONG phrase, and for each elementary
      *> item in one type declaration there is a corresponding elementary item in the other type declaration,
      *> starting at the same relative byte or bit position and having the same length in bytes or bits."
      *>
      *> The four legs below are the FOUR THINGS THAT PREDICATE HAS TO GET RIGHT, and every one of them was
      *> wrong or missing before kb/Work PB427, when the test was a type-NAME string plus a member-NAME path:
      *>   A  alternative 2 across DIFFERENT names -- OUTERG and INNERG are two differently-named subgroups
      *>      of one declaration, both at relative bit position 0 and both 32 bits long, so they ARE of the
      *>      same type and the MOVE is legal.  The name-path test refused it.
      *>   B  alternative 1 -- two whole items described with TYPE clauses referencing one declaration.
      *>   C  the same predicate under 8.8.4.2.3 SR1, the comparison rule, so the MOVE arm and the compare
      *>      arm cannot answer differently.
      *>   D  EQUIVALENT declarations in TWO source elements -- the contained program declares its own
      *>      SHAPE-T with the same name, the same STRONG phrase, no EXTERNAL clause and an identical
      *>      elementary layout, so 8.5.3.1's equivalence holds across the element boundary and both the
      *>      MOVE (14.9.25.3 SR2) and the CALL argument crossing (14.8.2.2, "If either the formal parameter
      *>      or the corresponding argument is a strongly-typed group item, both shall be of the same type")
      *>      are conforming.  The negative pb427-same-type-nonequivalent-declarations is this same shape
      *>      with a NON-equivalent declaration and is rejected.
      *> TYPEDEF ... STRONG is a COBOL-2002 introduction (13.18.58), so 2002 is the introducing edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB427SAMETYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NEST-T IS TYPEDEF STRONG.
          05 OUTERG.
             10 INNERG.
                15 LEAFX PIC X(4).
       01 N1 TYPE NEST-T.
       01 N2 TYPE NEST-T.
       01 SHAPE-T IS TYPEDEF STRONG.
          05 SA PIC X(3).
          05 SB PIC 9(3).
       01 OUTER-X TYPE SHAPE-T IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN.
      *> A -- alternative 2: subordinate items at the same relative position and length.
           MOVE "WXYZ" TO LEAFX OF N1
           MOVE OUTERG OF N1 TO INNERG OF N2
           DISPLAY "A=" LEAFX OF N2
      *> B -- alternative 1: whole typed items, one declaration.
           MOVE SPACES TO LEAFX OF N2
           MOVE N1 TO N2
           DISPLAY "B=" LEAFX OF N2
      *> C -- 8.8.4.2.3 SR1 over the same predicate.
           IF OUTERG OF N1 = INNERG OF N2
               DISPLAY "C=EQUAL"
           ELSE
               DISPLAY "C=UNEQUAL"
           END-IF
      *> D -- equivalent declarations in two source elements.
           MOVE "PQR" TO SA OF OUTER-X
           MOVE 123 TO SB OF OUTER-X
           CALL "PB427SAMETYPEIN" AS NESTED USING OUTER-X
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB427SAMETYPEIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHAPE-T IS TYPEDEF STRONG.
          05 SA PIC X(3).
          05 SB PIC 9(3).
       01 INNER-Y TYPE SHAPE-T.
       LINKAGE SECTION.
       01 LF TYPE SHAPE-T.
       PROCEDURE DIVISION USING LF.
       CMAIN.
           MOVE OUTER-X TO INNER-Y
           DISPLAY "D1=" SA OF INNER-Y "/" SB OF INNER-Y
           DISPLAY "D2=" SA OF LF "/" SB OF LF
           GOBACK.
       END PROGRAM PB427SAMETYPEIN.
       END PROGRAM PB427SAMETYPE.
