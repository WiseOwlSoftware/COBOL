      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-same-as-excluded-clauses
      *> rules: [2002-GR-13.16.47.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.47.3 GR1 - "The effect of the SAME AS clause is as
      *> though the data description identified by data-name-1 had been
      *> coded in place of the SAME AS clause, excluding the level-number,
      *> name, and the EXTERNAL, GLOBAL, REDEFINES, and SELECT WHEN clauses
      *> specified for data-name-1". Expected lines, from that text:
      *>   BASEA=BASE RD1=BASE S1=ZZZZ - S1 SAME AS RD1 (RD1 REDEFINES
      *>     BASEA) takes RD1's PIC X(4) but not its REDEFINES, so S1 has
      *>     storage of its own: MOVE "ZZZZ" TO S1 leaves BASEA and RD1;
      *>   IN-EXT1=EEEE IN-GLB1=GLOB - the nested program sees the external
      *>     EXT1 and the global GLB1 (the controls for the next two legs);
      *>   EXT1=IIII S2=QQQQ - S2 SAME AS EXT1 is not EXTERNAL: the nested
      *>     program's 01 S2 EXTERNAL is another item, so its MOVE "PPPP"
      *>     leaves the outer S2 at QQQQ, while its MOVE "IIII" to the
      *>     external EXT1 reaches the outer EXT1;
      *>   S3=GLOB GRP=GLOB! - S3 SAME AS GLB1 and the level-5 S5 SAME AS
      *>     GLB1 take GLB1's PIC X(4) VALUE "GLOB" (the VALUE clause is not
      *>     excluded) but keep their own level-numbers, and S5 is not
      *>     GLOBAL (GLOBAL is admitted only at level 1, so the entry is
      *>     legal only if it is excluded); that S3 is not GLOBAL is
      *>     refused in g2-same-as-global-excluded;
      *>   LEN-S=05 - REC-S SAME AS REC-A (REC-A SELECT WHEN OTHER) is REC-A's
      *>     five-character group without the SELECT WHEN clause; F2's other
      *>     entry REC-T has none, which §2002:13.16.49.2 SR2 admits only if
      *>     REC-S has none either (the compiler refuses the mixed form,
      *>     COBOL7343), so F2 compiles only if SELECT WHEN is excluded.
      *> A leg fails if an excluded clause is carried to the subject, or if
      *> the description (picture, size, VALUE) is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SAX01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G2SAX01A.DAT".
           SELECT F2 ASSIGN TO "G2SAX01B.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  REC-A SELECT WHEN OTHER.
           05 A-KEY PIC X.
           05 A-TXT PIC X(4).
       FD  F2.
       01  REC-S SAME AS REC-A.
       01  REC-T PIC X(5).
       WORKING-STORAGE SECTION.
       01  N PIC 99.
       01  BASEA PIC X(4) VALUE "BASE".
       01  RD1 REDEFINES BASEA PIC X(4).
       01  EXT1 PIC X(4) EXTERNAL.
       01  GLB1 PIC X(4) GLOBAL VALUE "GLOB".
       01  S1 SAME AS RD1.
       01  S2 SAME AS EXT1.
       01  S3 SAME AS GLB1.
       01  GRP.
           05 S5 SAME AS GLB1.
           05 S6 PIC X VALUE "!".
       PROCEDURE DIVISION.
           MOVE "ZZZZ" TO S1
           DISPLAY "BASEA=" BASEA " RD1=" RD1 " S1=" S1
           MOVE "EEEE" TO EXT1
           MOVE "QQQQ" TO S2
           CALL "G2SAX1N"
           DISPLAY "EXT1=" EXT1 " S2=" S2
           DISPLAY "S3=" S3 " GRP=" GRP
           MOVE FUNCTION LENGTH(REC-S) TO N
           DISPLAY "LEN-S=" N
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SAX1N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXT1 PIC X(4) EXTERNAL.
       01  S2 PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
           DISPLAY "IN-EXT1=" EXT1 " IN-GLB1=" GLB1
           MOVE "IIII" TO EXT1
           MOVE "PPPP" TO S2
           GOBACK.
       END PROGRAM G2SAX1N.
       END PROGRAM G2SAX01.
      *>--- test
      *> id: g2-same-as-global-excluded
      *> rules: [2002-GR-13.16.47.3-1]
      *> portable: unverified
      *>---
      *> §2002:13.16.47.3 GR1 - the SAME AS description excludes "the
      *> EXTERNAL, GLOBAL, REDEFINES, and SELECT WHEN clauses specified for
      *> data-name-1". S3 SAME AS GLB1 is therefore not GLOBAL, so the
      *> nested program G2SAX2N, which declares no S3, has no S3 in scope
      *> and its DISPLAY S3 is refused at that line. The companion of the
      *> accepted g2-same-as-excluded-clauses, where the nested program
      *> reads GLB1 itself (the GLOBAL control). Fails if S3 resolves in the
      *> nested program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SAX02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GLB1 PIC X(4) GLOBAL VALUE "GLOB".
       01  S3 SAME AS GLB1.
       PROCEDURE DIVISION.
           CALL "G2SAX2N"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SAX2N.
       PROCEDURE DIVISION.
           DISPLAY GLB1 S3
           GOBACK.
       END PROGRAM G2SAX2N.
       END PROGRAM G2SAX02.
      *>--- test
      *> id: g2-same-as-group-usage-sign
      *> rules: [2002-GR-13.16.47.3-3, 2002-GR-13.16.47.3-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.47.3 GR3 - "If an alphanumeric group item or
      *> strongly-typed group item to which data-name-1 is subordinate
      *> contains a USAGE clause, the effect is as though that USAGE clause
      *> had been specified for the subject of the entry."
      *> §2002:13.16.47.3 GR5 - the same for "a SIGN clause" of "an
      *> alphanumeric group item, national group item, or strongly-typed
      *> group item".
      *> The subjects sit in working storage (X1-X3, P1, P2) and in a
      *> record description entry under a CD (C1-C2): §2002:A.1.1.2 "A
      *> record description consists of a set of data description
      *> entries", and §2002:13.16.47.2 SR7 restricts only data-name-1 to
      *> the file, working-storage, local-storage or linkage section.
      *> The national-group leg is in working storage only (X3): the
      *> communications facility omits national data (§2002:A NOTE
      *> "Support for data of classes boolean and national and exception
      *> handling are intentionally omitted from the obsolete
      *> communications facility.").
      *> SR9 holds: WS-REC, CDREC and REC3 carry no USAGE, SIGN or
      *> GROUP-USAGE clause.
      *> USAGE legs (GR3): WA is under W1 USAGE BINARY (alphanumeric
      *> group), SE OF V1 under V1 TYPE ST, ST TYPEDEF STRONG USAGE BINARY
      *> (§2002:13.16.56.3 GR3: the clauses are assumed by data defined
      *> using the type-name). So X1, C1 and P1 are as though PIC 9(4)
      *> USAGE BINARY: each BYTE-LENGTH (§2002:15.12.3 RV1) equals that
      *> of BCTL PIC 9(4) USAGE BINARY. The leg can fail: were the USAGE
      *> dropped, the subject would be PIC 9(4) display, the size of DCTL;
      *> line CTL-DIFFER Y shows BCTL and DCTL differ in size here (the
      *> implementor's binary sizing), so the equality discriminates.
      *> SIGN legs (GR5): WB is under W2 SIGN IS LEADING SEPARATE
      *> (alphanumeric group), SS OF V2 under a strong type with SIGN IS
      *> LEADING SEPARATE, WC under W3 GROUP-USAGE NATIONAL SIGN IS
      *> TRAILING SEPARATE (national group). By §2002:13.16.50.3 GR6a
      *> the separate sign is a character position that is not a digit
      *> position, so each S9(3) subject is 4 positions long:
      *> FUNCTION LENGTH (§2002:15.39.3 RV3 alphanumeric, RV2 national)
      *> gives 4 for X2, C2, P2, X3; without the inherited clause it
      *> would be 3. By GR6 a) and b) -12 in a LEADING SEPARATE item is
      *> "-012" (WS-REC(1:4), CDREC(1:4)) and in the TRAILING SEPARATE
      *> national item is N"012-" (X3N redefines X3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SAU01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 USAGE BINARY.
           05 WA PIC 9(4).
       01  W2 SIGN IS LEADING SEPARATE.
           05 WB PIC S9(3).
       01  W3 GROUP-USAGE NATIONAL SIGN IS TRAILING SEPARATE.
           05 WC PIC S9(3) USAGE NATIONAL.
       01  ST TYPEDEF STRONG USAGE BINARY.
           05 SE PIC 9(4).
       01  SU TYPEDEF STRONG SIGN IS LEADING SEPARATE.
           05 SS PIC S9(3).
       01  V1 TYPE ST.
       01  V2 TYPE SU.
       01  BCTL PIC 9(4) USAGE BINARY.
       01  DCTL PIC 9(4).
       01  WS-REC.
           05 X2 SAME AS WB.
           05 X1 SAME AS WA.
       01  REC3.
           05 X3 SAME AS WC.
       01  REC3N REDEFINES REC3.
           05 X3N PIC N(4).
       01  P1 SAME AS SE OF V1.
       01  P2 SAME AS SS OF V2.
       01  N1 PIC 9.
       01  N2 PIC 9.
       01  N3 PIC 9.
       01  N4 PIC 9.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 C2 SAME AS WB.
           05 C1 SAME AS WA.
       PROCEDURE DIVISION.
           MOVE 1234 TO X1 C1 P1
           MOVE -12 TO X2 C2 P2 X3
           IF FUNCTION BYTE-LENGTH(BCTL) NOT =
              FUNCTION BYTE-LENGTH(DCTL)
              DISPLAY "CTL-DIFFER Y"
           ELSE
              DISPLAY "CTL-DIFFER N"
           END-IF
           IF FUNCTION BYTE-LENGTH(X1) = FUNCTION BYTE-LENGTH(BCTL)
              DISPLAY "X1-BINARY Y"
           ELSE
              DISPLAY "X1-BINARY N"
           END-IF
           IF FUNCTION BYTE-LENGTH(C1) = FUNCTION BYTE-LENGTH(BCTL)
              DISPLAY "C1-BINARY Y"
           ELSE
              DISPLAY "C1-BINARY N"
           END-IF
           IF FUNCTION BYTE-LENGTH(P1) = FUNCTION BYTE-LENGTH(BCTL)
              DISPLAY "P1-BINARY Y"
           ELSE
              DISPLAY "P1-BINARY N"
           END-IF
           IF X1 = 1234 AND C1 = 1234 AND P1 = 1234
              DISPLAY "VALUES Y"
           ELSE
              DISPLAY "VALUES N"
           END-IF
           MOVE FUNCTION LENGTH(X2) TO N1
           MOVE FUNCTION LENGTH(C2) TO N2
           MOVE FUNCTION LENGTH(P2) TO N3
           MOVE FUNCTION LENGTH(X3) TO N4
           DISPLAY "LEN " N1 " " N2 " " N3 " " N4
           DISPLAY "IMG [" WS-REC(1:4) "][" CDREC(1:4) "]"
           IF X3N = N"012-"
              DISPLAY "X3-TRAILING Y"
           ELSE
              DISPLAY "X3-TRAILING N"
           END-IF
           GOBACK.
       END PROGRAM G2SAU01.
      *>--- test
      *> id: g2-same-as-qualified
      *> rules: [2002-SR-13.16.47.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.47.2 SR1 - "Data-name-1 may be qualified." F is
      *> declared three times, with three different descriptions, so each
      *> SAME AS resolves only through its qualifier: OF, IN, and two
      *> levels. By §2002:13.16.47.3 GR1 each subject is "as though the data
      *> description identified by data-name-1 had been coded in place of
      *> the SAME AS clause" (the VALUE clause included), so:
      *>   S1 SAME AS F OF R2 is PIC 9(5) VALUE 12: S1=00012, after MOVE 7
      *>     S1=00007, LEN=05;
      *>   S2 SAME AS F IN R1 is PIC X(3) VALUE "AAA": S2=AAA, after
      *>     MOVE "XY" S2=XY | (padded to 3), LEN=03;
      *>   S3 SAME AS F OF G OF R3 is PIC X(2) VALUE "GG": S3=GG, LEN=02.
      *> A leg fails if a qualified data-name-1 is refused, or resolves to
      *> another F (each F differs in class, size and value).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SAQ01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 99.
       01  R1.
           05 F PIC X(3) VALUE "AAA".
       01  R2.
           05 F PIC 9(5) VALUE 12.
       01  R3.
           05 G.
              10 F PIC X(2) VALUE "GG".
       01  S1 SAME AS F OF R2.
       01  S2 SAME AS F IN R1.
       01  S3 SAME AS F OF G OF R3.
       PROCEDURE DIVISION.
           DISPLAY "S1=" S1
           DISPLAY "S2=" S2
           DISPLAY "S3=" S3
           MOVE 7 TO S1
           MOVE "XY" TO S2
           DISPLAY "S1=" S1
           MOVE FUNCTION LENGTH(S1) TO N
           DISPLAY "LEN=" N
           DISPLAY "S2=" S2 "|"
           MOVE FUNCTION LENGTH(S2) TO N
           DISPLAY "LEN=" N
           MOVE FUNCTION LENGTH(S3) TO N
           DISPLAY "LEN=" N
           GOBACK.
       END PROGRAM G2SAQ01.
      *>--- test
      *> id: pb5658_same_as_subscripted_refused
      *> rules: [2002-SR-13.16.47.2-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - COBOL-2014 refuses a subscript on SAME AS
      *> data-name-1, "Data-name-1 shall not be subscripted.", and
      *> COBOL-2023 a data-name-1 subject to an OCCURS clause.
      *>   cite.py: OK  §2014:13.18.49.2 SR1
      *>   cite.py: OK  §2023:13.18.49.3 SR1
      *> COBOL-2002 admits it (pb5658_same_as_subscripted).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658S2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT.
          05 TE OCCURS 2.
             10 TA PIC X(3).
       01 C1 SAME AS TA (2).
       PROCEDURE DIVISION.
           DISPLAY C1
           STOP RUN.
      *>--- test
      *> id: pb5658_same_as_subscripted
      *> rules: [2002-SR-13.16.47.2-1, 2002-SR-13.16.47.2-5, 2002-GR-13.16.47.3-1, 2002-SR-8.4.1.2.2-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - at COBOL-2002 SAME AS data-name-1 takes a
      *> subscript: its rule says only "Data-name-1 may be qualified."
      *>   cite.py: OK  §2002:13.16.47.2 SR1
      *> A data-name-n operand is a "User-defined word, including
      *> qualification and subscription if needed".
      *>   cite.py: OK  §2002:5.1.3
      *> A table element reference shall be subscripted, and each
      *> subscript is an integer literal (docs/conformance, D-CLAUSE-
      *> SUBSCRIPT).
      *>   cite.py: OK  §2002:8.4.1.2.2 SR5
      *> SR5 forbids an OCCURS clause in the description of data-name-1
      *> itself, so the subscripted target is an item subordinate to
      *> one.
      *>   cite.py: OK  §2002:13.16.47.2 SR5
      *> GR1: "as though the data description identified by data-name-1
      *> had been coded in place of the SAME AS clause", so C1 is PIC
      *> X(3) and D1 is PIC 9(2) VALUE 7.
      *>   cite.py: OK  §2002:13.16.47.3 GR1
      *> Fails if the subscripted operand is refused, or the copy loses
      *> its size or its VALUE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658S1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT.
          05 TE OCCURS 2.
             10 TA PIC X(3).
             10 TB PIC 9(2) VALUE 7.
       01 C1 SAME AS TA (2).
       01 D1 SAME AS TB OF TE (1).
       01 LEN PIC 9.
       PROCEDURE DIVISION.
           DISPLAY "[" D1 "]"
           MOVE "ABCD" TO C1
           MOVE 123 TO D1
           MOVE FUNCTION LENGTH (C1) TO LEN
           DISPLAY "[" C1 "] [" D1 "] " LEN
           GOBACK.
       END PROGRAM P5658S1.
      *>--- test
      *> id: pb5658_same_as_table_unsubscripted
      *> rules: [2002-SR-13.16.47.2-1, 2002-SR-8.4.1.2.2-5]
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - SAME AS TA names a table element without its
      *> subscript; a table element reference shall be subscripted,
      *> COBOL2270.
      *>   cite.py: OK  §2002:8.4.1.2.2 SR5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658S3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT.
          05 TE OCCURS 2.
             10 TA PIC X(3).
       01 C1 SAME AS TA.
       PROCEDURE DIVISION.
           DISPLAY C1
           STOP RUN.
      *>--- test
      *> id: g2-same-as-cd-level-88
      *> rules: [2002-SR-13.16.47.2-2]
      *> portable: unverified
      *>---
      *> §2002:13.16.47.2 SR2 - "A data description entry that specifies
      *> the SAME AS clause shall not be immediately followed by a
      *> subordinate data description entry or level 88 entry." X SAME
      *> AS W sits in a record description entry under an output CD
      *> (§2002:A.1.1.2) and is immediately followed by the level 88
      *> entry X-AB, so the entry is refused (COBOL1555). Fails if the
      *> compiler accepts it in the communication section. The
      *> subordinate-entry leg is g2-same-as-cd-subordinate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SAC04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(2).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           TEXT LENGTH IS TL
           STATUS KEY IS SK.
       01  CR.
           05 X SAME AS W.
              88 X-AB VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-same-as-cd-subordinate
      *> rules: [2002-SR-13.16.47.2-2]
      *> portable: unverified
      *>---
      *> §2002:13.16.47.2 SR2 - "A data description entry that specifies
      *> the SAME AS clause shall not be immediately followed by a
      *> subordinate data description entry or level 88 entry." X SAME
      *> AS W sits in a record description entry under an output CD
      *> (§2002:A.1.1.2: "A record description consists of a set of data
      *> description entries") and is immediately followed by the
      *> subordinate entry 10 Y, so the entry is refused (COBOL1555).
      *> Fails if the compiler accepts it in the communication section.
      *> The level 88 leg is g2-same-as-cd-level-88.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SAC03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(2).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           TEXT LENGTH IS TL
           STATUS KEY IS SK.
       01  CR.
           05 X SAME AS W.
              10 Y PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-same-as-cycle-ancestor
      *> rules: [2002-SR-13.16.47.2-3]
      *> portable: unverified
      *>---
      *> §2002:13.16.47.2 SR3 - "The description of data-name-1, including
      *> its subordinate data items, shall not contain a SAME AS clause that
      *> references ... any group item to which this entry is subordinate."
      *> The subject A is subordinate to G; its data-name-1 B has a
      *> subordinate C described SAME AS G, so the entry for A violates
      *> SR3; symmetrically, for the subject C (subordinate to B) data-name-1
      *> G has the subordinate A described SAME AS B. The program is refused
      *> (the compiler reports it at C).
      *> Every other SAME AS rule holds: B and G are level 1 groups in
      *> working storage (SR7), neither SAME AS entry is followed by a
      *> subordinate (SR2), and G and B carry no USAGE, SIGN or GROUP-USAGE
      *> (SR9). Fails if the program is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SAC06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 A SAME AS B.
       01  B.
           05 C SAME AS G.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
      *>--- test
      *> id: g2-same-as-cycle-subject
      *> rules: [2002-SR-13.16.47.2-3]
      *> portable: unverified
      *>---
      *> §2002:13.16.47.2 SR3 - "The description of data-name-1, including
      *> its subordinate data items, shall not contain a SAME AS clause that
      *> references the subject of the entry". For the subject A1,
      *> data-name-1 is B1, whose own description is SAME AS A1: it
      *> references the subject, so the pair is refused (each entry
      *> violates SR3 with the other as its data-name-1). The ancestor leg
      *> is g2-same-as-cycle-ancestor; accepted SAME AS controls are
      *> g2-same-as-qualified and g2-same-as-77-elementary. Fails if the
      *> program is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SAC05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1 SAME AS B1.
       01  B1 SAME AS A1.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
      *>--- test
      *> id: g2-same-as-cd-occurs-subordinate
      *> rules: [2002-SR-13.16.47.2-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.47.2 SR5 - "The description of data-name-1 shall
      *> not contain an OCCURS clause. However, items subordinate to
      *> data-name-1 may contain OCCURS clauses." The granted form, with
      *> the subject in a record description entry under an output CD:
      *> §2002:A.1.1 "The communication description entry is followed by
      *> none, one, or more record description entries" and
      *> §2002:A.1.1.2 "A record description consists of a set of data
      *> description entries"; §2002:13.16.47.2 SR7 restricts only
      *> data-name-1 ("described in the file, working-storage,
      *> local-storage, or linkage section"), so the subject X may sit
      *> in CR. Data-name-1 is WT, a level 1 working-storage group with
      *> no OCCURS of its own; its subordinate WE has OCCURS 3.
      *> By §2002:13.16.47.3 GR1 and GR2 a), X is a group whose
      *> subordinate WE OCCURS 3 has the same description: MOVE "ABC"
      *> TO X fills WE OF X (1) to (3) with A, B, C, so elements 1 and 3
      *> are "AC", FUNCTION LENGTH(X) is 3, and the record CR with Z =
      *> "-" is "ABC-". Fails if the subordinate OCCURS is refused, or
      *> if the copied table loses its occurrences or its size.
      *> The refused form is g2-same-as-cd-occurs-target.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SAC01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WT.
           05 WE PIC X OCCURS 3.
       01  L   PIC 9.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           TEXT LENGTH IS TL
           STATUS KEY IS SK.
       01  CR.
           05 X SAME AS WT.
           05 Z PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO X
           MOVE "-" TO Z
           MOVE FUNCTION LENGTH(X) TO L
           DISPLAY "[" WE OF X (1) WE OF X (3) "] " L
           DISPLAY "[" CR "]"
           GOBACK.
       END PROGRAM G2SAC01.
