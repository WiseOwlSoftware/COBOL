      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-subscript-bound-each-side
      *> rules: [2002-GR-8.4.1.2.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.4.1.2.3 GR2 - "The value of a subscript shall be a
      *> positive integer. ... If the value of the subscript is not a
      *> positive integer or is less than one or greater than the highest
      *> permissible occurrence number, the EC-BOUND-SUBSCRIPT exception
      *> condition is set to exist." T has OCCURS 3: the permissible
      *> occurrence numbers are 1, 2 and 3.
      *> Checking is enabled by >>TURN ... CHECKING ON (§2002:7.2.19.3
      *> GR4; the default is OFF, GR1). The declarative records the
      *> exception-name (§2002:15.28.2 RV1, left-justified, space
      *> padded, so the comparison to the literal is exact) and RESUME AT
      *> NEXT STATEMENT continues at the DISPLAY (§2002:14.8.31.3 GR2).
      *>   B0  IDX = 0    less than one          -> "B0 Y"
      *>   B-  IDX = -1   not positive           -> "B- Y"
      *>   B1  IDX = 1    lowest occurrence      -> "B1 N 11"
      *>   B3  IDX = 3    highest occurrence     -> "B3 N 33"
      *>   B4  IDX = 4    greater than OCCURS 3  -> "B4 Y"
      *>   BF  J / 2 with J = 3, i.e. 1.5: not an integer
      *>       (also §2002:8.4.1.2.3 GR1b)       -> "BF Y"
      *> Each leg can fail: an unraised condition prints N, a raise on a
      *> legal subscript prints Y or loses the element value, and a
      *> truncated 1.5 would read T (1) silently.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SUB11.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 T PIC 9(2) OCCURS 3 TIMES.
       01  IDX PIC S9(2) VALUE 0.
       01  J   PIC 9 VALUE 3.
       01  R   PIC 9(2) VALUE 0.
       01  HIT PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       BOUND-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       BOUND-PARA.
           IF FUNCTION EXCEPTION-STATUS = "EC-BOUND-SUBSCRIPT"
               MOVE "Y" TO HIT
           ELSE
               MOVE "?" TO HIT
           END-IF.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           MOVE "112233" TO G.
           MOVE 0 TO IDX.
           MOVE "N" TO HIT.
           MOVE T (IDX) TO R.
           DISPLAY "B0 " HIT.
           MOVE -1 TO IDX.
           MOVE "N" TO HIT.
           MOVE T (IDX) TO R.
           DISPLAY "B- " HIT.
           MOVE 1 TO IDX.
           MOVE "N" TO HIT.
           MOVE T (IDX) TO R.
           DISPLAY "B1 " HIT " " R.
           MOVE 3 TO IDX.
           MOVE "N" TO HIT.
           MOVE T (IDX) TO R.
           DISPLAY "B3 " HIT " " R.
           MOVE 4 TO IDX.
           MOVE "N" TO HIT.
           MOVE T (IDX) TO R.
           DISPLAY "B4 " HIT.
           MOVE "N" TO HIT.
           MOVE T (J / 2) TO R.
           DISPLAY "BF " HIT.
           GOBACK.
       END PROGRAM G2SUB11.
      *>--- test
      *> id: g2-subscript-cd-condition-non-table
      *> rules: [2002-SR-8.4.1.2.2-2]
      *> portable: unverified
      *>---
      *> §2002:8.4.1.2.2 SR2 - "If a subscript is specified, the data
      *> description entry describing qualified-data-name-1 or the
      *> conditional variable associated with qualified-condition-name-1
      *> shall contain an OCCURS clause or shall be subordinate to a
      *> data description entry that contains an OCCURS clause."
      *> S1-ONE is a condition-name whose conditional variable S1, in
      *> the record under CD CDOUT, has no OCCURS clause and no
      *> ancestor that has one, so S1-ONE (2) is refused.
      *> The accepted half is g2-subscript-cd-table-element.
      *> The communication facility is obsolete at 2002 (COBOL0903).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SUB04.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 T1 PIC X OCCURS 3 TIMES.
           05 S1 PIC 9.
              88 S1-ONE VALUE 1.
       PROCEDURE DIVISION.
           IF S1-ONE (2) DISPLAY "X".
           STOP RUN.
      *>--- test
      *> id: g2-subscript-cd-entry-name-non-table
      *> rules: [2002-SR-8.4.1.2.2-2]
      *> portable: unverified
      *>---
      *> §2002:8.4.1.2.2 SR2 - "If a subscript is specified, the data
      *> description entry describing qualified-data-name-1 or the
      *> conditional variable associated with qualified-condition-name-1
      *> shall contain an OCCURS clause or shall be subordinate to a
      *> data description entry that contains an OCCURS clause."
      *> TL is the TEXT LENGTH data-name the CD entry itself defines,
      *> an elementary 02 PICTURE 9(4) under data-name-0 with no
      *> OCCURS (§2002:A.1.2.3 GR16 implicit description), so TL (1)
      *> is refused.
      *> The accepted half is g2-subscript-cd-table-element.
      *> The communication facility is obsolete at 2002 (COBOL0903).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SUB05.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 T1 PIC X OCCURS 3 TIMES.
           05 S1 PIC 9.
              88 S1-ONE VALUE 1.
       PROCEDURE DIVISION.
           DISPLAY TL (1).
           STOP RUN.
      *>--- test
      *> id: g2-subscript-cd-record-non-table
      *> rules: [2002-SR-8.4.1.2.2-2]
      *> portable: unverified
      *>---
      *> §2002:8.4.1.2.2 SR2 - "If a subscript is specified, the data
      *> description entry describing qualified-data-name-1 or the
      *> conditional variable associated with qualified-condition-name-1
      *> shall contain an OCCURS clause or shall be subordinate to a
      *> data description entry that contains an OCCURS clause."
      *> S1, in the record under CD CDOUT, has no OCCURS clause and
      *> no ancestor that has one (CDREC, and the CD entry, has none),
      *> so S1 (2) is refused.
      *> The accepted half is g2-subscript-cd-table-element.
      *> The communication facility is obsolete at 2002 (COBOL0903).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SUB03.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 T1 PIC X OCCURS 3 TIMES.
           05 S1 PIC 9.
              88 S1-ONE VALUE 1.
       PROCEDURE DIVISION.
           MOVE 1 TO S1 (2).
           STOP RUN.
      *>--- test
      *> id: g2-subscript-cd-table-element
      *> rules: [2002-SR-8.4.1.2.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.4.1.2.2 SR2 - "If a subscript is specified, the data
      *> description entry describing qualified-data-name-1 or the
      *> conditional variable associated with qualified-condition-name-1
      *> shall contain an OCCURS clause or shall be subordinate to a
      *> data description entry that contains an OCCURS clause." At
      *> 2002 qualified-data-name-1 reaches the communication section
      *> (§2002:8.4.1.1.1 file-cd-report-qualifier). The accepted half:
      *> - T1 under CDOUT contains an OCCURS clause: T1 OF CDREC IN
      *>   CDOUT (I + 1) is T1 (3) (S1 [ABY]); its condition-name T1-Y
      *>   takes the subscript of its conditional variable (S2, S3);
      *> - GA and GB are subordinate to G, which contains the OCCURS
      *>   clause (S4 RQ from "PQRS");
      *> - SD2 and EK2 are data-names the CD entry itself defines under
      *>   DESTINATION TABLE OCCURS 2 TIMES (§2002:A.1.2.3 GR16, "02
      *>   data-name OCCURS integer-1 TIMES" over ERROR KEY PIC X and
      *>   SYMBOLIC DESTINATION PIC X(12)), which "may be referenced
      *>   only by subscripting" (§2002:A.1.2.2 SR12) (S5).
      *> The refused half is g2-subscript-cd-*-non-table beside it.
      *> Each leg can fail: a refused subscript fails the compile; a
      *> wrong occurrence prints another letter or destination.
      *> The communication facility is obsolete at 2002 (COBOL0903).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SUB02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  I PIC 9 VALUE 2.
       COMMUNICATION SECTION.
       CD  CDT FOR OUTPUT
           DESTINATION COUNT IS DC2
           TEXT LENGTH IS TL2
           STATUS KEY IS SK2
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS EK2
           SYMBOLIC DESTINATION IS SD2.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 T1 PIC X OCCURS 3 TIMES.
              88 T1-Y VALUE "Y".
           05 G OCCURS 2 TIMES.
              10 GA PIC X.
              10 GB PIC X.
           05 S1 PIC 9.
       PROCEDURE DIVISION.
           MOVE "ABCPQRS0" TO CDREC.
           MOVE "Y" TO T1 OF CDREC IN CDOUT (I + 1).
           DISPLAY "S1 [" T1 (1) T1 (2) T1 (3) "]".
           IF T1-Y (3)
               DISPLAY "S2 TRUE"
           ELSE
               DISPLAY "S2 FALSE"
           END-IF.
           IF T1-Y OF T1 IN CDOUT (1)
               DISPLAY "S3 TRUE"
           ELSE
               DISPLAY "S3 FALSE"
           END-IF.
           DISPLAY "S4 " GA (2) GB OF G (1).
           MOVE "DEST1" TO SD2 (1).
           MOVE "DEST2" TO SD2 (2).
           MOVE "E" TO EK2 (2).
           DISPLAY "S5 [" SD2 (2) "][" SD2 (1) "]" EK2 (2).
           GOBACK.
       END PROGRAM G2SUB02.
      *>--- test
      *> id: g2-subscript-index-cd-foreign-cd
      *> rules: [2002-SR-8.4.1.2.2-4]
      *> portable: unverified
      *>---
      *> §2002:8.4.1.2.2 SR4 - "Index-name-1 shall correspond to a data
      *> description entry in the hierarchy of the table being
      *> referenced that contains an INDEXED BY phrase specifying that
      *> index-name." At 2002 the table may be described in a record
      *> under a CD entry (§2002:A.1.2.2 SR9, §2002:8.4.1.1.1).
      *> CX is the index-name of the CD record table CE; it is in no
      *> INDEXED BY of the hierarchy of WE, so WE (CX) is refused.
      *> The communication facility is obsolete at 2002 (COBOL0903).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2IDX03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WT.
           05 WE PIC X OCCURS 3 TIMES INDEXED BY WX.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 CE PIC X(2) OCCURS 3 TIMES INDEXED BY CX.
           05 G OCCURS 2 TIMES INDEXED BY GX.
              10 E PIC X OCCURS 2 TIMES INDEXED BY EX.
       PROCEDURE DIVISION.
           MOVE "AABBCCPQRS" TO CDREC.
           MOVE "XYZ" TO WT.
           SET CX TO 2.
           SET WX TO 1.
           SET GX TO 2.
           SET EX TO 1.
           DISPLAY WE (CX).
           STOP RUN.
      *>--- test
      *> id: g2-subscript-index-cd-foreign-ws
      *> rules: [2002-SR-8.4.1.2.2-4]
      *> portable: unverified
      *>---
      *> §2002:8.4.1.2.2 SR4 - "Index-name-1 shall correspond to a data
      *> description entry in the hierarchy of the table being
      *> referenced that contains an INDEXED BY phrase specifying that
      *> index-name." At 2002 the table may be described in a record
      *> under a CD entry (§2002:A.1.2.2 SR9, §2002:8.4.1.1.1).
      *> WX is the index-name of the working-storage table WE; it is in
      *> no INDEXED BY of the hierarchy of CE, so CE (WX) is refused.
      *> The communication facility is obsolete at 2002 (COBOL0903).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2IDX02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WT.
           05 WE PIC X OCCURS 3 TIMES INDEXED BY WX.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 CE PIC X(2) OCCURS 3 TIMES INDEXED BY CX.
           05 G OCCURS 2 TIMES INDEXED BY GX.
              10 E PIC X OCCURS 2 TIMES INDEXED BY EX.
       PROCEDURE DIVISION.
           MOVE "AABBCCPQRS" TO CDREC.
           MOVE "XYZ" TO WT.
           SET CX TO 2.
           SET WX TO 1.
           SET GX TO 2.
           SET EX TO 1.
           DISPLAY CE (WX).
           STOP RUN.
      *>--- test
      *> id: g2-subscript-index-cd-table
      *> rules: [2002-SR-8.4.1.2.2-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.4.1.2.2 SR4 - "Index-name-1 shall correspond to a data
      *> description entry in the hierarchy of the table being
      *> referenced that contains an INDEXED BY phrase specifying that
      *> index-name." At 2002 the table may be described in a record
      *> under a CD entry (§2002:A.1.2.2 SR9, §2002:8.4.1.1.1).
      *> CX is in CE's own INDEXED BY: CE (CX), CE (CX + 1), CE (CX - 1)
      *> are occurrences 2, 3, 1 (§2002:8.4.1.2.3 GR1c) - X1 BB CC AA;
      *> qualified by the cd-name, X2 BB. GX (of G) and EX (of E) are
      *> both in the hierarchy of E: E (GX, EX) is row 2 col 1 = R and
      *> E (GX - 1, EX + 1) row 1 col 2 = Q - X3 RQ. Every leg can fail:
      *> a refused index-name fails the compile, a wrong occurrence
      *> mapping prints other letters. The refused half is
      *> g2-subscript-index-cd-foreign-* beside it.
      *> The communication facility is obsolete at 2002 (COBOL0903).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2IDX01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WT.
           05 WE PIC X OCCURS 3 TIMES INDEXED BY WX.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 CE PIC X(2) OCCURS 3 TIMES INDEXED BY CX.
           05 G OCCURS 2 TIMES INDEXED BY GX.
              10 E PIC X OCCURS 2 TIMES INDEXED BY EX.
       PROCEDURE DIVISION.
           MOVE "AABBCCPQRS" TO CDREC.
           MOVE "XYZ" TO WT.
           SET CX TO 2.
           SET WX TO 1.
           SET GX TO 2.
           SET EX TO 1.
           DISPLAY "X1 " CE (CX) " " CE (CX + 1) " " CE (CX - 1).
           DISPLAY "X2 " CE OF CDREC IN CDOUT (CX).
           DISPLAY "X3 " E (GX, EX) E (GX - 1, EX + 1).
           GOBACK.
       END PROGRAM G2IDX01.
      *>--- test
      *> id: g2-subscript-all-function-and-sort
      *> rules: [2002-SR-8.4.1.2.2-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.4.1.2.2 SR6 - "The subscript ALL may be used only when
      *> the subscripted identifier is used as an intrinsic function
      *> argument or to identify the table in the table format of the
      *> SORT statement." Both granted contexts, accepted and run (the
      *> refusal elsewhere is pb1030-all-subscript-outside-function).
      *> Intrinsic argument: "the effect is as if each table element
      *> associated with that subscript position were specified", the
      *> rightmost ALL varying fastest (§2002:15.2).
      *>   K = 4 1 3 2: SUM 10, MAX 4, ORD-MIN 2            -> "A1 10 4 2"
      *>   E = (c a b)(f e d), so E (ALL, ALL) is c a b f e d:
      *>   MAX f; ORD-MAX 4 (row-major; column-major c f a e b d
      *>   would give 2); MIN (E (2, ALL)) d; ORD-MIN 2      -> "A2 f 4 d 2"
      *>   (§2002:15.58.3 RV1: "the position of the argument-1 having
      *>   the greatest value in the argument-1 series").
      *> SORT table format: "the rightmost subscript shall be the word
      *> ALL" for a table under two OCCURS levels (§2002:14.8.36.2 SR13;
      *> §2002:8.4.1.2.2 SR5). The key is E itself, named as
      *> data-name-1 ("shall be the same as, or subordinate to, the
      *> data item referenced by data-name-2", §2002:14.8.36.2 SR14a;
      *> "The data items referenced by the specifications of
      *> data-name-1 are the key data items", §2002:14.8.36.3 GR2).
      *> SORT E (2, ALL) ASCENDING KEY E orders only row 2, lower value
      *> first (GR18a) -> "A3 cabdef"; SORT E (1, ALL) DESCENDING KEY E
      *> orders row 1, higher value first (GR18b) -> "A4 cbadef".
      *> Each leg can fail: a refused ALL fails the compile; ALL
      *> expanded to one element or in the wrong order changes SUM,
      *> ORD-MAX or ORD-MIN; a SORT over the wrong row changes M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SUB10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 K PIC 9 OCCURS 4 TIMES.
       01  M.
           05 R OCCURS 2 TIMES.
              10 E PIC X OCCURS 3 TIMES.
       01  N2 PIC 99.
       01  N1 PIC 9.
       01  N3 PIC 9.
       01  C1 PIC X.
       01  C2 PIC X.
       01  N4 PIC 9.
       01  N5 PIC 9.
       PROCEDURE DIVISION.
           MOVE "4132" TO G.
           MOVE "cabfed" TO M.
           COMPUTE N2 = FUNCTION SUM (K (ALL)).
           COMPUTE N1 = FUNCTION MAX (K (ALL)).
           COMPUTE N3 = FUNCTION ORD-MIN (K (ALL)).
           DISPLAY "A1 " N2 " " N1 " " N3.
           MOVE FUNCTION MAX (E (ALL, ALL)) TO C1.
           COMPUTE N4 = FUNCTION ORD-MAX (E (ALL, ALL)).
           MOVE FUNCTION MIN (E (2, ALL)) TO C2.
           COMPUTE N5 = FUNCTION ORD-MIN (E (ALL, ALL)).
           DISPLAY "A2 " C1 " " N4 " " C2 " " N5.
           SORT E (2, ALL) ASCENDING KEY E.
           DISPLAY "A3 " M.
           SORT E (1, ALL) DESCENDING KEY E.
           DISPLAY "A4 " M.
           GOBACK.
       END PROGRAM G2SUB10.
      *>--- test
      *> id: g2-subscript-all-condition-name
      *> rules: [2002-SR-8.4.1.2.2-7]
      *> portable: unverified
      *>---
      *> §2002:8.4.1.2.2 SR7 - "ALL shall not be specified if
      *> qualified-condition-name-1 is specified." E-ONE is a
      *> condition-name whose conditional variable E is a table element
      *> (OCCURS 3), so a subscript on it is otherwise permitted (SR2);
      *> E-ONE (ALL) writes the subscript ALL on a
      *> qualified-condition-name-1 and is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALL01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 E PIC 9 OCCURS 3 TIMES VALUE 1.
              88 E-ONE VALUE 1.
       PROCEDURE DIVISION.
           IF E-ONE (ALL) DISPLAY "X".
           STOP RUN.
