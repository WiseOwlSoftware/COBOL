      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-constant-cd-as-if-written
      *> rules: [2002-GR-13.9.3-1, 2002-SR-13.9.2-9, 2002-SR-13.9.2-11]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> Constant entries written in the COMMUNICATION SECTION after a
      *> CD entry, where the 2002 data division format places them
      *> (§2002:13.1.1 general format: COMMUNICATION SECTION.
      *> {communication-description-entry
      *>  [constant-entry | record-description-entry] ...} ...).
      *> §2002:13.9.3 GR1 - "the effect of specifying constant-name-1 in
      *> other than this entry is as if literal-1 or the text
      *> represented by compilation-variable-name-1 were written where
      *> constant-name-1 is written". K1 (AS 7) is written as a MOVE
      *> sending operand (W-N PIC 99 receives 07), as a relation
      *> object (W-7 = K1, where
      *> W-7 PIC 99 VALUE 7, is true) and as a PICTURE repetition count
      *> (CR-A PIC X(K1) is X(7), §2002:13.9.2 SR2, so
      *> FUNCTION LENGTH(CR-A) is 7); K6 (AS "HELLO") moves HELLO; K4
      *> (FROM CV, >>DEFINE CV AS "ABC") moves ABC, and W-ABC (VALUE
      *> "ABC") = K4 is true. Each leg fails if the constant under the
      *> CD is not replaced by its literal (wrong value, wrong length,
      *> or an undefined-name refusal).
      *> §2002:13.9.2 SR9 - "If constant-name-1 duplicates another
      *> constant-name, the specification ... shall be the same": KD is
      *> declared AS 4 in working-storage and again AS 4 under the CD;
      *> the same specification is accepted and KD moves 04 (the leg
      *> fails if a same-specification duplicate is refused).
      *> §2002:13.9.2 SR11 - "Data-name-1 and data-name-2, if defined in
      *> the report section, shall reference elementary report items":
      *> KE (LENGTH OF EL) under the CD names the elementary report item
      *> EL PIC X(5), so it is accepted and KE is 5 (§2002:13.9.3 GR6);
      *> the leg fails if the elementary report item is refused or KE is
      *> any other value.
      *> The communication facility is obsolete at 2002; its obsolete
      *> warning (COBOL0903) does not fail an accepted case.
       >>DEFINE CV AS "ABC"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CNP01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "G2CNP01.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       WORKING-STORAGE SECTION.
       01  W-N PIC 99 VALUE 0.
       01  W-X PIC X(5) VALUE SPACES.
       01  W-C PIC X(3) VALUE SPACES.
       01  W-7 PIC 99 VALUE 7.
       01  W-ABC PIC X(3) VALUE "ABC".
       01  KD CONSTANT AS 4.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  K1 CONSTANT AS 7.
       01  K6 CONSTANT AS "HELLO".
       01  K4 CONSTANT FROM CV.
       01  KD CONSTANT AS 4.
       01  KE CONSTANT AS LENGTH OF EL.
       01  CDREC.
           05 CR-A PIC X(K1).
           05 CR-B PIC X(4).
       REPORT SECTION.
       RD  RP PAGE LIMIT IS 10 LINES.
       01  DL TYPE DE LINE PLUS 1.
           03  EL COLUMN 1 PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
           MOVE K1 TO W-N
           DISPLAY "K1=" W-N
           IF W-7 = K1
               DISPLAY "K1-EQ-7"
           ELSE
               DISPLAY "K1-NE-7"
           END-IF
           MOVE FUNCTION LENGTH(CR-A) TO W-N
           DISPLAY "LEN-CR-A=" W-N
           MOVE K6 TO W-X
           DISPLAY "K6=" W-X
           MOVE K4 TO W-C
           DISPLAY "K4=" W-C
           IF W-ABC = K4
               DISPLAY "K4-EQ-ABC"
           ELSE
               DISPLAY "K4-NE-ABC"
           END-IF
           MOVE KD TO W-N
           DISPLAY "KD=" W-N
           MOVE KE TO W-N
           DISPLAY "KE=" W-N
           GOBACK.
       END PROGRAM G2CNP01.
      *>--- test
      *> id: g2con01_cd_constant_entries
      *> rules: [2002-SR-13.9.2-1, 2002-SR-13.9.2-4, 2002-SR-13.9.2-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> Constant entries written in the COMMUNICATION SECTION, after a CD
      *> entry (the 2002 data division format: communication-description-
      *> entry followed by constant-entry | record-description-entry).
      *> §2002:13.9.2 SR1 - "If the operand of the constant entry consists
      *>   of a single numeric literal, that operand is treated as a
      *>   literal, not as an arithmetic-expression." KC AS 2.5 is the
      *>   literal 2.5 (§2002:13.9.3 GR1: as if literal-1 were written);
      *>   KE AS 2.5 + 0 is an arithmetic expression, truncated to the
      *>   integer 2 (§2002:13.9.3 GR4, §2002:7.2.5.2 GR2).
      *>   Lines KC= and K2= pin SR1; KE= is its contrast.
      *> §2002:13.9.2 SR5 (positive half) - KA AS KB + 1 depends on KB,
      *>   not on KA: legal, value 3 + 1 = 4 (line KA=), and KA is an
      *>   integer so it sizes CR-A as X(4) (§2002:13.9.2 SR2).
      *> §2002:13.9.2 SR4 (positive half) - KL AS LENGTH OF CR-B and KR
      *>   AS LENGTH OF CDREC name CD record items whose lengths do not
      *>   depend on KL or KR: legal, values 5 and 4 + 5 = 9 (§2002:13.9.3
      *>   GR6, LENGTH of an alphanumeric item = its character positions).
      *>   Negatives: g2con02-cd-constant-length-cycle (SR4),
      *>   g2con03-cd-constant-value-cycle (SR5).
      *> DERIVATION: receivers are numeric-edited PIC 9.9 (the decimal
      *>   point is an insertion character, so the shown text is fixed by
      *>   the editing rules, not by DISPLAY's implementor conversion):
      *>   MOVE KC -> 2.5; MOVE KE -> 2.0; COMPUTE KC * 2 = 5.0 -> 5.0
      *>   (4.0 if KC were the integer 2); KA 04, KL 05, KR 09 in PIC 99.
      *> Fails if: the single literal is evaluated as an expression and
      *>   truncated (KC=2.0, K2=4.0), a constant under a CD is refused, or a
      *>   legal dependency is reported as a cycle.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CON01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-E     PIC 9.9.
       01  W-L     PIC 99.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  KC CONSTANT AS 2.5.
       01  KE CONSTANT AS 2.5 + 0.
       01  KB CONSTANT AS 3.
       01  KA CONSTANT AS KB + 1.
       01  CDREC.
           05  CR-A PIC X(KA).
           05  CR-B PIC X(5).
       01  KL CONSTANT AS LENGTH OF CR-B.
       01  KR CONSTANT AS LENGTH OF CDREC.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE KC TO W-E.
           DISPLAY "KC=" W-E.
           MOVE KE TO W-E.
           DISPLAY "KE=" W-E.
           COMPUTE W-E = KC * 2.
           DISPLAY "K2=" W-E.
           MOVE KA TO W-L.
           DISPLAY "KA=" W-L.
           MOVE KL TO W-L.
           DISPLAY "KL=" W-L.
           MOVE KR TO W-L.
           DISPLAY "KR=" W-L.
           GOBACK.
       END PROGRAM G2CON01.
      *>--- test
      *> id: g2-constant-cd-length-any-length
      *> rules: [2002-SR-13.9.2-10]
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR10 - "Data-name-1 and data-name-2 shall not be
      *> described with the ANY LENGTH clause". In the nested program
      *> G2CON05I, K is a constant entry under a CD (§2002:13.1.1) whose
      *> LENGTH OF operand L is a linkage item described PIC X ANY
      *> LENGTH (§2002:13.16.2); the program is refused at the K entry
      *> (it fails if the CD constant takes some length for L and
      *> compiles).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CON05.
       PROCEDURE DIVISION.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CON05I.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X ANY LENGTH.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  K CONSTANT AS LENGTH OF L.
       01  CDREC PIC X(10).
       PROCEDURE DIVISION USING L.
           GOBACK.
       END PROGRAM G2CON05I.
       END PROGRAM G2CON05.
      *>--- test
      *> id: g2-constant-cd-length-report-group
      *> rules: [2002-SR-13.9.2-11]
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR11 - "Data-name-1 and data-name-2, if defined in
      *> the report section, shall reference elementary report items".
      *> KG is a constant entry under a CD (§2002:13.1.1) whose LENGTH
      *> OF operand DL is a report group (it has the subordinate entry
      *> EL), not an elementary report item; the program is refused at
      *> the KG entry (it fails if the group's length is taken and the
      *> program compiles).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CON06.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "G2CON06.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  KG CONSTANT AS LENGTH OF DL.
       01  CDREC PIC X(10).
       REPORT SECTION.
       RD  RP PAGE LIMIT IS 10 LINES.
       01  DL TYPE DE LINE PLUS 1.
           03  EL COLUMN 1 PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
           DISPLAY KG
           STOP RUN.
      *>--- test
      *> id: g2002_constant_entries_under_cd
      *> rules: [2002-SR-13.9.2-2, 2002-SR-13.9.2-7, 2002-GR-13.9.3-2, 2002-GR-13.9.3-4, 2002-GR-13.9.3-5, 2002-GR-13.9.3-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> Every constant entry below is written in the COMMUNICATION
      *> SECTION after a CD entry, a position the 2002 data division
      *> grants (§2002:A.1.1 "COMMUNICATION SECTION . constant-entry")
      *> and the 2023 twin rows cannot reach (2023 has no communication
      *> section). The facility is obsolete at 2002 (COBOL0903 warning).
      *>
      *> §2002:13.9.3 GR6 - "If the LENGTH phrase is specified, the
      *> class and category of constant-name-1 is numeric." Value as
      *> the LENGTH function (§2002:15.39.3 RV2/RV3), "when data-name-2
      *> is a variable-length data item, the maximum size of the data
      *> item is used":
      *>   KA  = LENGTH OF WA (X(5))              = 5  -> "KA=0005"
      *>   KNL = LENGTH OF WN (N(3)), national
      *>         character positions (RV2)         = 3  -> "KNL=0003"
      *>   KGL = LENGTH OF G, G = X(2) + X(3) OCCURS 1 TO 4 DEPENDING
      *>         ON GD, GD = 1: the MAXIMUM 2+4*3  = 14 -> "KGL=0014"
      *>         (the current size, 5, would fail the leg)
      *> §2002:13.9.3 GR5 - BYTE-LENGTH, the same maximum exception; one
      *>   byte per alphanumeric position is this compiler's documented
      *>   width (FUNCTION BYTE-LENGTH, INTRINSICS_DESIGN):
      *>   KB  = BYTE-LENGTH OF WA                = 5  -> "KB=0005"
      *>   KGB = BYTE-LENGTH OF G (maximum)        = 14 -> "KGB=0014"
      *> §2002:13.9.3 GR4 - "it is evaluated in accordance with 7.2.5"
      *>   and "Constant-name-1 is an integer"; §2002:7.2.5.2 GR1
      *>   standard arithmetic, GR2 truncation to the integer part:
      *>   KC  = 2 + 3 * 4                         = 14 -> "KC=0014"
      *>   KT  = 7 / 2 = 3.5 -> 3                       -> "KT=0003"
      *>   K32 = 1234567890123456789012345678901 * 1001 / 1001:
      *>     the exact product 1235802458013580245801358024579901 (34
      *>     digits) is "truncated to 32 significant digits"
      *>     (§2002:8.8.1.3.4) to ...4579900; the quotient
      *>     1234567890123456789012345678900.999.. truncates to 32
      *>     digits (§2002:8.8.1.3.5) as ...8900.9, and GR2 of 7.2.5.2
      *>     keeps ...678900. Exact or 34-digit arithmetic gives ...901.
      *>     -> "K32=1234567890123456789012345678900"
      *>   KD  = KC * 2 = 28 (a prior constant as a literal operand,
      *>         §2002:13.9.2 SR2 within SR7's "operands shall be
      *>         literals")                             -> "KD=0028"
      *> §2002:13.9.2 SR7 - each expression above is formed per 7.2.5
      *>   (fixed-point literal operands, no exponentiation, within the
      *>   standard range) and is ACCEPTED; the refused forms are the
      *>   g2002-constant-arith-* cases beside this one.
      *> §2002:13.9.3 GR2 - the class and category of a literal-1
      *>   constant is that of literal-1:
      *>   KS = "LIT" alphanumeric: MOVE KS TO WS X(5) pads right
      *>        -> "KS=[LIT  ]", and WS = KS compares equal (shorter
      *>        operand space-extended)             -> "KS-EQ"
      *>   KN = 12.5 numeric with scale: MOVE to WD 99V99 holds 12.50,
      *>        ADD KN (an ADD operand must be numeric) gives 25.00, and
      *>        MOVE WD to the edited WE PIC 99.99 shows it -> "KN=25.00"
      *>   KNAT = N"AB" national: MOVE to N(3) and compare with N"AB "
      *>        -> "NAT-EQ"
      *>   KCV FROM CV1 (>>DEFINE CV1 AS 42): numeric, ADD to 0 -> 42
      *>        -> "KCV=0042"
      *> §2002:13.9.2 SR2 - constant-names in literal positions (MOVE,
      *>   ADD, relation, arithmetic-expression operand) and, being
      *>   integers, as PICTURE repetitions: B1 PIC X(KA) is X(5) and
      *>   B2 PIC 9(KT) is 9(3), so CDREC after MOVE KS TO B1, MOVE KC
      *>   TO B2 is                                  -> "CDREC=[LIT  014]"
       >>DEFINE CV1 AS 42
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CON07.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WREC.
          05 WA PIC X(5).
          05 WN PIC N(3).
       01 GD PIC 9 VALUE 1.
       01 G.
          05 GH PIC X(2).
          05 GE PIC X(3) OCCURS 1 TO 4 DEPENDING ON GD.
       01 W1   PIC 9(4).
       01 W2   PIC 9(4).
       01 W3   PIC 9(4).
       01 W31  PIC 9(31).
       01 WS   PIC X(5).
       01 WD   PIC 99V99.
       01 WE   PIC 99.99.
       01 WNAT PIC N(3).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  KA   CONSTANT AS LENGTH OF WA OF WREC.
       01  KNL  CONSTANT AS LENGTH OF WN IN WREC.
       01  KGL  CONSTANT AS LENGTH OF G.
       01  KB   CONSTANT AS BYTE-LENGTH OF WA IN WREC.
       01  KGB  CONSTANT AS BYTE-LENGTH OF G.
       01  KC   CONSTANT AS 2 + 3 * 4.
       01  KT   CONSTANT AS 7 / 2.
       01  K32  CONSTANT AS 1234567890123456789012345678901 * 1001
                             / 1001.
       01  KD   CONSTANT AS KC * 2.
       01  KS   CONSTANT AS "LIT".
       01  KN   CONSTANT AS 12.5.
       01  KNAT CONSTANT AS N"AB".
       01  KCV  CONSTANT FROM CV1.
       01  CDREC.
           05 B1 PIC X(KA).
           05 B2 PIC 9(KT).
       PROCEDURE DIVISION.
           MOVE KA TO W1
           MOVE KNL TO W2
           MOVE KGL TO W3
           DISPLAY "KA=" W1 " KNL=" W2 " KGL=" W3
           MOVE KB TO W1
           MOVE KGB TO W2
           DISPLAY "KB=" W1 " KGB=" W2
           MOVE KC TO W1
           MOVE KT TO W2
           MOVE KD TO W3
           DISPLAY "KC=" W1 " KT=" W2 " KD=" W3
           MOVE K32 TO W31
           DISPLAY "K32=" W31
           MOVE KS TO WS
           DISPLAY "KS=[" WS "]"
           IF WS = KS
               DISPLAY "KS-EQ"
           ELSE
               DISPLAY "KS-NE"
           END-IF
           MOVE KN TO WD
           ADD KN TO WD
           MOVE WD TO WE
           DISPLAY "KN=" WE
           MOVE KNAT TO WNAT
           IF WNAT = N"AB "
               DISPLAY "NAT-EQ"
           ELSE
               DISPLAY "NAT-NE"
           END-IF
           MOVE 0 TO W1
           ADD KCV TO W1
           DISPLAY "KCV=" W1
           MOVE KS TO B1
           MOVE KC TO B2
           DISPLAY "CDREC=[" CDREC "]"
           GOBACK.
       END PROGRAM G2CON07.
      *>--- test
      *> id: pb5709-constant-length-data-name-subscript
      *> rules: [2002-SR-13.9.2-3, 2002-GR-13.9.3-3, 2002-GR-13.9.3-5, 2002-GR-13.9.3-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR3 - "Data-name-1 and data-name-2 may be
      *> qualified." The 2002 constant entry has no rule that the
      *> operand's subscripts be literals (that rule is §2014:13.10.2
      *> SR3, "All subscripts of data-name-1 and data-name-2 shall be
      *> literals", and §2023:13.10.3 SR3), so a subscript is an ordinary
      *> one (§2002:8.4.1.2.2) and a data-name may be written.
      *> §2002:13.9.3 GR6 / GR5: the value is that of the LENGTH /
      *> BYTE-LENGTH function, and every occurrence of a table element
      *> has the same length, so the subscript never changes it.
      *>   K1 = 3  LENGTH OF E (I)           E is PIC X(3)
      *>   K2 = 3  BYTE-LENGTH OF E (I + 1)  an arithmetic subscript
      *>   K3 = 4  LENGTH OF C OF R (I J)    C PIC X(4) in a two-level
      *>                                     table, qualified
      *> A leg fails if the constant entry is refused (the 2023 literal
      *> rule applied at 2002) or the value is that of another item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5709OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 2.
       01 J PIC 9 VALUE 3.
       01 T.
          05 E PIC X(3) OCCURS 4.
       01 TT.
          05 R OCCURS 2.
             10 C PIC X(4) OCCURS 5.
       01 K1 CONSTANT AS LENGTH OF E (I).
       01 K2 CONSTANT AS BYTE-LENGTH OF E (I + 1).
       01 K3 CONSTANT AS LENGTH OF C OF R (I J).
       PROCEDURE DIVISION.
           DISPLAY "K1=" K1 " K2=" K2 " K3=" K3
           GOBACK.
       END PROGRAM PB5709OK.
      *>--- test
      *> id: g2con02-cd-constant-length-cycle
      *> rules: [2002-SR-13.9.2-4]
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR4 - "The length of data-name-1 or data-name-2 shall
      *>   not be dependent, directly or indirectly, upon the value of
      *>   constant-name-1." Both the constant entry and its LENGTH OF
      *>   operand are in the COMMUNICATION SECTION, under a CD: CR-A is
      *>   PIC X(KL) and KL is LENGTH OF CR-A, so CR-A's length depends on
      *>   KL. Expected: refused (COBOL1547). Legal twin:
      *>   g2con01_cd_constant_entries (KL, KR).
      *> Fails if: the dependency check does not reach CD records.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CON02.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05  CR-A PIC X(KL).
       01  KL CONSTANT AS LENGTH OF CR-A.
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2con03-cd-constant-value-cycle
      *> rules: [2002-SR-13.9.2-5]
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR5 - "Neither the value of literal-1 nor the value
      *>   of any of the literals in arithmetic-expression-1 shall be
      *>   dependent, directly or indirectly, upon the value of
      *>   constant-name-1." Constant entries in the COMMUNICATION SECTION,
      *>   under a CD: KA AS KB + 1 and KB AS KA + 1, so KA's value depends
      *>   on itself indirectly through KB. Expected: refused (COBOL1547).
      *>   Legal twin: g2con01_cd_constant_entries (KA AS KB + 1, KB AS 3).
      *> Fails if: the cycle check does not reach constants under a CD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CON03.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  KA CONSTANT AS KB + 1.
       01  KB CONSTANT AS KA + 1.
       01  CDREC PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2-constant-cd-figurative
      *> rules: [2002-SR-13.9.2-6]
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR6 - "Neither literal-1 nor any of the literals
      *> in arithmetic-expression-1 shall be a figurative constant". KZ
      *> is a
      *> constant entry in the COMMUNICATION SECTION after a CD entry
      *> (§2002:13.1.1) whose literal-1 is the figurative constant ZERO;
      *> the program is refused at the KZ entry (it fails if a constant
      *> under a CD escapes the check and compiles).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CNP02.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  KZ CONSTANT AS ZERO.
       01  CDREC PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2002-constant-arith-compilation-variable
      *> rules: [2002-SR-13.9.2-7]
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR7 - "Arithmetic-expression-1 shall be formed in
      *> accordance with 7.2.5, Compile-time arithmetic expressions, with
      *> the exception that all of the operands shall be literals and
      *> none shall be compilation-variable-names."
      *> SR7 "none shall be compilation-variable-names": CV1 is defined
      *> by >>DEFINE CV1 AS 3 and named as an operand of the expression.
      *> The constant entry is written under a CD (§2002:A.1.1), the
      *> 2002-only position; the accepted forms are
      *> g2002_constant_entries_under_cd. Refused COBOL1547 at the entry.
       >>DEFINE CV1 AS 3
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CON11.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           TEXT LENGTH IS TL
           STATUS KEY IS SK.
       01  K CONSTANT AS CV1 + 1.
       PROCEDURE DIVISION.
           MOVE K TO W
           DISPLAY "W=" W
           STOP RUN.
      *>--- test
      *> id: g2002-constant-arith-divide-by-zero
      *> rules: [2002-SR-13.9.2-7]
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR7 - "Arithmetic-expression-1 shall be formed in
      *> accordance with 7.2.5, Compile-time arithmetic expressions, with
      *> the exception that all of the operands shall be literals and
      *> none shall be compilation-variable-names."
      *> §2002:7.2.5.1 SR1c "a division by zero does not occur":
      *> K CONSTANT AS 6 / 0 violates it.
      *> The constant entry is written under a CD (§2002:A.1.1), the
      *> 2002-only position; the accepted forms are
      *> g2002_constant_entries_under_cd. Refused COBOL1547 at the entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CON10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           TEXT LENGTH IS TL
           STATUS KEY IS SK.
       01  K CONSTANT AS 6 / 0.
       PROCEDURE DIVISION.
           MOVE K TO W
           DISPLAY "W=" W
           STOP RUN.
      *>--- test
      *> id: g2002-constant-arith-exponent
      *> rules: [2002-SR-13.9.2-7]
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR7 - "Arithmetic-expression-1 shall be formed in
      *> accordance with 7.2.5, Compile-time arithmetic expressions, with
      *> the exception that all of the operands shall be literals and
      *> none shall be compilation-variable-names."
      *> §2002:7.2.5.1 SR1a "The exponentiation operator shall not be
      *> specified": K CONSTANT AS 2 ** 3 violates it.
      *> The constant entry is written under a CD (§2002:A.1.1), the
      *> 2002-only position; the accepted forms are
      *> g2002_constant_entries_under_cd. Refused COBOL1547 at the entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CON08.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           TEXT LENGTH IS TL
           STATUS KEY IS SK.
       01  K CONSTANT AS 2 ** 3.
       PROCEDURE DIVISION.
           MOVE K TO W
           DISPLAY "W=" W
           STOP RUN.
