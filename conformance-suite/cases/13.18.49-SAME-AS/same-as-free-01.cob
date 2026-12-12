*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: typedef_same_as
*> rules: [GR-13.18.49.4-1, FMT-13.18.49.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> SAME AS (ISO 13.18.49, COBOL-2002; P10 Step 16). The subject takes the SAME data description as
      *> data-name-1's entry, subordinates included (GR1/GR2), via the ONE ExpandTypes/CloneItem machinery:
      *> an ELEMENTARY copy (the VALUE clause rides the copy - GR1 excludes only level/name/CONSTANT RECORD/
      *> EXTERNAL/GLOBAL/REDEFINES/SELECT WHEN), a GROUP copy whose subordinates renumber relative to the
      *> subject (GR2b - qualified references prove the copied hierarchy), SAME AS + OCCURS (13.16.3 SR12 -
      *> a table of the copied description), and a copied STRONG type identity (P2 SAME AS P1 stays the same
      *> strong type, so the whole-record MOVE + relation are legal - 14.9.25.3 SR2 / 8.8.4.2.3 SR1; the
      *> unsigned-leaf ordering is the 8.8.4.2.12 element order).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAME-AS-P10TS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PROTO-AMT PIC 9(3)V99 VALUE 1.5.
       01 W-COPY SAME AS PROTO-AMT.
       01 CUST-REC.
          05 CUST-ID   PIC 9(4).
          05 CUST-NAME PIC X(6).
       01 REC-A SAME AS CUST-REC.
       01 OUTER-REC.
          05 INNER-REC SAME AS CUST-REC.
          05 TAG PIC X.
       01 TBL.
          05 ROW-REC SAME AS CUST-REC OCCURS 2.
       01 POINT-T TYPEDEF STRONG.
          05 PX PIC 9(3).
          05 PY PIC 9(3).
       01 P1 TYPE POINT-T.
       01 P2 SAME AS P1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "W0=[" W-COPY "]".
           MOVE 2.25 TO W-COPY.
           DISPLAY "W1=[" W-COPY "]".
           MOVE 42 TO CUST-ID OF REC-A.
           MOVE "ALICE" TO CUST-NAME OF REC-A.
           DISPLAY "A=[" CUST-ID OF REC-A "][" CUST-NAME OF REC-A "]".
           MOVE 7 TO CUST-ID OF INNER-REC.
           MOVE "DEEP" TO CUST-NAME OF INNER-REC.
           MOVE "Z" TO TAG.
           DISPLAY "N=[" CUST-ID OF INNER-REC "][" CUST-NAME OF INNER-REC
               "][" TAG "]".
           MOVE 8 TO CUST-ID OF ROW-REC (1).
           MOVE "BOB" TO CUST-NAME OF ROW-REC (1).
           MOVE 9 TO CUST-ID OF ROW-REC (2).
           MOVE "CAROL" TO CUST-NAME OF ROW-REC (2).
           DISPLAY "T1=[" CUST-ID OF ROW-REC (1) "]["
               CUST-NAME OF ROW-REC (1) "]".
           DISPLAY "T2=[" CUST-ID OF ROW-REC (2) "]["
               CUST-NAME OF ROW-REC (2) "]".
           MOVE 10 TO PX OF P1.
           MOVE 20 TO PY OF P1.
           MOVE P1 TO P2.
           IF P1 = P2
               DISPLAY "SAME-EQ"
           END-IF.
           MOVE 99 TO PY OF P2.
           IF P1 < P2
               DISPLAY "SAME-LT"
           END-IF.
           GOBACK.
END PROGRAM SAME-AS-P10TS.
*>--- test
*> id: pb3682_same_as_after_length_constant
*> rules: [GR-13.18.49.4-1, GR-13.18.60.4-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3682 - A COPY OF A GROUP THE COMPILER MEASURED FIRST IS THE GROUP AS WRITTEN.
      *>   13.10.4 GR6 (cite.py: OK  13.10.4 6)) gives LENGTH OF its value "as specified in the LENGTH intrinsic function", which
      *>   measures the item as described - so the compiler completes X's description (its group usage reaching its members,
      *>   13.18.60.4 GR1, cite.py: OK  13.18.60.4 1)) when the constant entry C names it, BEFORE the SAME AS entry copies X.
      *>   13.18.49.4 GR1 copies the description "as though ... coded in place" (cite.py: OK  13.18.49.4 1)), so V is the same
      *>   group as X whether or not C measured X first: two members, and a length equal to X's.
      *>   Before the fix the copy took the header's profile without its provenance and read it as a WRITTEN PICTURE on a group
      *>   (COBOL2191), and its members had no profile to take (COBOL0881).
      *>   Each leg can fail: the program is refused; V has no members; V is not the length of X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3682M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE BINARY-LONG.
          05 XA.
          05 XB.
       01 C CONSTANT AS LENGTH OF X.
       01 V SAME AS X.
       01 N PIC 9(2).
       PROCEDURE DIVISION.
           MOVE 5 TO XA OF V
           MOVE 6 TO XB OF V
           ADD XA OF V TO XB OF V GIVING N
           DISPLAY N
           IF C = FUNCTION LENGTH(V)
              DISPLAY "SAME"
           END-IF
           GOBACK.
END PROGRAM P3682M.
*>--- test
*> id: pb3682_same_as_picture_less_group_usage
*> rules: [GR-13.18.49.4-1, GR-13.18.60.4-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3682 - 13.18.49.4 GR1: the SAME AS clause describes the subject as though the description of data-name-1 "had been coded
      *> in place" - the group X of two picture-less BINARY-LONG members (13.18.60.4 GR1; cite.py: OK  13.18.60.4 1)) has subordinate
      *> items, so its copy V has them too, under the same names (13.18.49.4 GR2 a)). The copy was taken before the usage walk shed
      *> X's profile, so V was an ELEMENTARY item of the group's usage with no members (and a quarter of X's size).
      *> Each leg can fail: the members are missing, or they alias one another.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3682K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE BINARY-LONG.
          05 XA.
          05 XB.
       01 V SAME AS X.
       01 N PIC 9(2).
       PROCEDURE DIVISION.
           MOVE 5 TO XA OF V
           MOVE 6 TO XB OF V
           ADD XA OF V TO XB OF V GIVING N
           DISPLAY N
           GOBACK.
END PROGRAM P3682K.
*>--- test
*> id: w66g_pb1300_type_same_as_composition
*> rules: [GR-13.18.49.4-3, GR-13.18.49.4-5, GR-13.18.57.4-1, GR-13.18.57.4-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1300 -- TYPE / SAME AS transfer the WHOLE described
      *> clause set, including BASED and a VALUE-implied PICTURE, and
      *> SAME AS takes a group's USAGE / SIGN only from the group kinds
      *> its rules name.
      *> cite.py --check 13.18.57.4 "excluding the level-number, name,
      *>   alignment, and the GLOBAL, SELECT WHEN, and TYPEDEF clauses
      *>   specified for type-name-1" -> OK §2023:13.18.57.4 GR1
      *> cite.py --check 13.18.58.4 "All other data description clauses
      *>   and subordinate data descriptions are assumed by data defined
      *>   using the type-name" -> OK §2023:13.18.58.4 GR3
      *> cite.py --check 13.18.57.4 "When the description of type-name-1
      *>   includes an implicit PICTURE clause derived from a VALUE
      *>   clause, that implicit PICTURE clause becomes part of the
      *>   description of the subject of the entry" -> OK §2023:13.18.57.4 GR3
      *> cite.py --check 13.18.49.4 "If an alphanumeric group item or
      *>   strongly-typed group item to which data-name-1 is subordinate
      *>   contains a USAGE clause" -> OK §2023:13.18.49.4 GR3
      *> cite.py --check 13.18.49.4 "If an alphanumeric group item,
      *>   national group item, or strongly-typed group item to which
      *>   data-name-1 is subordinate contains a SIGN clause"
      *>   -> OK §2023:13.18.49.4 GR5
      *> DERIVATION:
      *>  BASED is in neither GR-1 exclusion list, so X (TYPE T, T BASED)
      *>  and S (SAME AS B, B BASED) are based: after SET ADDRESS OF they
      *>  ARE Y's storage -> X=[HELLO]; MOVE "WORLD" TO X -> Y=[WORLD];
      *>  S=[WORLD].
      *>  U's implicit PICTURE is X(4) (SR9: the length of "ABCD"), and
      *>  GR3 makes it W's: W holds "Q" padded -> W=[Q   ] LEN 4;
      *>  V (no own VALUE) -> V=[ABCD] LEN 4.
      *>  TG's member M implies X(2); R reproduces it -> R=[XY7] LEN 3.
      *>  U2 implies X(2). W2's own literal "QRSTUV" is 6 characters;
      *>  §2023:13.18.63.3 SR4 bounds a literal by "the size indicated by an
      *>  explicit PICTURE clause" and W2's is implicit, so no syntax
      *>  rule applies and the value initializes the 2-character item
      *>  (DETERMINATION, kb/Work PB1300) -> W2=[QR] LEN 2.
      *>  AE is under an ALPHANUMERIC group with USAGE COMP-5, so GR3
      *>  gives SA that usage: PIC 9(4) COMP-5 -> BYTE-LENGTH 2.
      *>  E is under H, a group subordinate to a GROUP-USAGE NATIONAL
      *>  group, so H is a NATIONAL group (§2023:13.18.29.3 SR3) and GR3 does
      *>  not carry its USAGE: ES is E's own PIC 9(3), usage display
      *>  -> BYTE-LENGTH 3 (E itself is national: 6).
      *>  NE is under a NATIONAL group with SIGN LEADING SEPARATE; GR5
      *>  names national groups, so NS is PIC S9(3) SIGN LEADING
      *>  SEPARATE, usage display -> BYTE-LENGTH 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W66GPB13.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF BASED PIC X(5).
       01  X TYPE T.
       01  B BASED PIC X(5).
       01  S SAME AS B.
       01  Y               PIC X(5) VALUE "HELLO".
       01  U TYPEDEF VALUE "ABCD".
       01  W TYPE U VALUE "Q".
       01  V TYPE U.
       01  TG TYPEDEF.
           05  M VALUE "XY".
           05  N           PIC 9 VALUE 7.
       01  R TYPE TG.
       01  U2 TYPEDEF VALUE "AB".
       01  W2 TYPE U2 VALUE "QRSTUV".
       01  A USAGE COMP-5.
           05  AE          PIC 9(4).
       01  SA SAME AS AE.
       01  G GROUP-USAGE NATIONAL.
           05  H USAGE NATIONAL.
               10  E       PIC 9(3).
       01  ES SAME AS E.
       01  NG GROUP-USAGE NATIONAL SIGN LEADING SEPARATE.
           05  NE          PIC S9(3).
       01  NS SAME AS NE.
       PROCEDURE DIVISION.
           SET ADDRESS OF X TO ADDRESS OF Y.
           DISPLAY "X=[" X "]".
           MOVE "WORLD" TO X.
           DISPLAY "Y=[" Y "]".
           SET ADDRESS OF S TO ADDRESS OF Y.
           DISPLAY "S=[" S "]".
           DISPLAY "W=[" W "] LEN " FUNCTION LENGTH(W).
           DISPLAY "V=[" V "] LEN " FUNCTION LENGTH(V).
           DISPLAY "R=[" R "] LEN " FUNCTION LENGTH(R).
           DISPLAY "W2=[" W2 "] LEN " FUNCTION LENGTH(W2).
           DISPLAY "SA " FUNCTION BYTE-LENGTH(SA).
           DISPLAY "E " FUNCTION BYTE-LENGTH(E)
               " ES " FUNCTION BYTE-LENGTH(ES).
           DISPLAY "NS " FUNCTION BYTE-LENGTH(NS).
           GOBACK.
END PROGRAM W66GPB13.
*>--- test
*> id: pb1302-same-as-cycle-through-subordinate
*> rules: [SR-13.18.49.3-3]
*> portable: unverified
*>---
      *> ISO 13.18.49.3 SR3: 'Neither the description of data-name-1 nor the
      *>   description of any data items subordinate to the subject of the
      *>   entry shall directly or indirectly contain a SAME AS clause that
      *>   references the subject of the entry or any group item to which this
      *>   entry is subordinate.' G (data-name-1 of H) holds Y SAME AS H. The
      *>   subordinate is written FIRST, the order that used to truncate the
      *>   cycle into a cascade COBOL0881 (kb/Work PB1302).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1302NSA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 X PIC X.
          05 Y SAME AS H.
       01 H SAME AS G.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "UNREACHABLE"
           STOP RUN.
*>--- test
*> id: pb3682-same-as-group-with-usage-not-level-1
*> rules: [SR-13.18.49.3-7]
*> portable: unverified
*>---
      *> kb/Work PB3682 - ISO 13.18.49.3 SR7: "Data-name-1 shall reference an elementary item or a level 1 group item" (cite.py: OK  13.18.49.3 7)).
      *> H is a level 5 GROUP whose USAGE clause entry bind answered with a PICTURE profile before its subordinates were
      *> parsed; the clause is copied before 13.18.60.4 GR1 sheds that profile, so the test read H as elementary and accepted it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3682I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 H USAGE BINARY-LONG.
             10 A.
             10 B.
       01 S SAME AS H.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb3682_same_as_leaf_under_group_usage
*> rules: [SR-13.18.49.3-7, GR-13.18.49.4-3, GR-13.18.60.4-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3682 - 13.18.49.3 SR7 (cite.py: OK  13.18.49.3 7)): data-name-1 "shall reference an elementary item or a level 1
      *> group item", and E, with no subordinate entries, is an elementary item. Its USAGE comes from the group G
      *> (13.18.60.4 GR1), so the description SAME AS copies has no PICTURE of its own at the time the clause is expanded: the
      *> check read the PICTURE and refused E as "not elementary". 13.18.49.4 GR3 (cite.py: OK  13.18.49.4 3)): the USAGE clause of
      *> the alphanumeric group G to which data-name-1 is subordinate takes effect as though specified for the subject, so S is a
      *> BINARY-LONG item too. Each leg can fail: the clause is refused, S is a picture-less item with no usage, or S aliases E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3682O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G USAGE BINARY-LONG.
          05 E.
       01 S SAME AS E.
       01 N PIC 9(2).
       PROCEDURE DIVISION.
           MOVE 5 TO E
           MOVE E TO S
           ADD 2 TO S
           MOVE S TO N
           DISPLAY N
           MOVE E TO N
           DISPLAY N
           GOBACK.
END PROGRAM P3682O.
*>--- test
*> id: pb889-group-usage-over-same-as
*> rules: [SR-13.18.49.3-9]
*> portable: unverified
*>---
      *> kb/Work PB889 - ISO 13.18.49.3 SR9: "A group item to which the subject of the entry is subordinate
      *> shall not contain a GROUP-USAGE, SIGN, or USAGE clause." THREE clauses. The binder's ancestor walk
      *> tested SIGN and USAGE only, so a GROUP-USAGE NATIONAL group over a SAME AS entry compiled clean.
      *> The picture of SRC2 is N(4) on purpose: over a PIC X source the 13.18.60.3 SR12 picture/usage rule
      *> (COBOL0881) would reject the entry first and MASK the SR9 answer (the note's Correction 1).
      *> Expected: COBOL1555 naming 13.18.49.3 SR9, at every edition that has SAME AS (2002+).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB889SAGU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC2 PIC N(4).
       01 OUTER GROUP-USAGE NATIONAL.
          02 INNER SAME AS SRC2.
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
*>--- test
*> id: pb889_type_to_optional_word
*> rules: [SR-13.18.49.3-9, SR-13.18.57.3-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB889 - the TYPE clause's Format 1 is printed "TYPE TO type-name-1" (ISO 13.18.57.2, rendered
      *> PDF page 524) with TYPE underlined and TO not: 5.2.3 makes TO an OPTIONAL word, so "TYPE TO T" and
      *> "TYPE T" are the same clause. The grammar used to spell the optional word as IS and rejected the
      *> standard's own spelling (COBOL0001 "unexpected 'TO'").
      *>
      *> It also pins the LEGAL side of 13.18.57.3 SR5 / 13.18.49.3 SR9: a group with NO GROUP-USAGE, SIGN
      *> or USAGE clause may hold TYPE and SAME AS subordinates. The negatives
      *> conformance-suite/cases/13.18.57-TYPE/pb889-group-usage-over-type / -over-same-as pin the illegal side.
      *>
      *> EXPECTED VALUES, DERIVED. 13.18.57.4 GR1: the effect is "as though the data description identified
      *> by type-name-1 had been coded in place of the TYPE clause", so both spellings give a group over
      *> PIC N(4) - 15.50.4 r3 (not a national GROUP: its superordinate has no GROUP-USAGE) counts it in
      *> alphanumeric character positions of a two-byte national item = 8. The SAME AS copy of SRC2 PIC N(4)
      *> is an elementary national item, 15.50.4 r2 = 4 national positions - and inside the alphanumeric group
      *> OUTER those occupy 8 alphanumeric positions like the others (the two-byte national character, 13.18.60.4
      *> GR8, pinned by determination D-N1), so OUTER = 8 + 8 + 8 = 24.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB889TYPETO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TSRC TYPEDEF.
          05 TN PIC N(4).
       01 SRC2 PIC N(4).
       01 OUTER.
          02 WITH-TO TYPE TO TSRC.
          02 WITHOUT-TO TYPE TSRC.
          02 COPIED SAME AS SRC2.
       PROCEDURE DIVISION.
           MOVE N"ABCD" TO TN OF WITH-TO
           MOVE N"EFGH" TO TN OF WITHOUT-TO
           MOVE N"IJKL" TO COPIED
           DISPLAY "LEN-TO=" FUNCTION LENGTH(WITH-TO)
           DISPLAY "LEN-NOTO=" FUNCTION LENGTH(WITHOUT-TO)
           DISPLAY "LEN-SAME=" FUNCTION LENGTH(COPIED)
           DISPLAY "LEN-OUTER=" FUNCTION LENGTH(OUTER)
           DISPLAY "V=" TN OF WITH-TO TN OF WITHOUT-TO COPIED
           GOBACK.
END PROGRAM PB889TYPETO.
