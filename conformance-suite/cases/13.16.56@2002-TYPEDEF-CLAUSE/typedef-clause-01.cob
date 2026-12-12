      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2002-cd-typedef-member-ambiguous
      *> rules: [2002-GR-13.16.56.3-1]
      *> portable: unverified
      *>---
      *> §2002:13.16.56.3 GR1 - "If there is more than one such group,
      *> qualification with the name of the group is necessary." TC is
      *> a type declaration under an output CD (§2002:A.1.1.2); CX and
      *> CY are both defined using TC, so the unqualified TA identifies
      *> no single item and the MOVE is refused. This refusal stands
      *> beside the accepted witness g2002-cd-typedef-member-refs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TDF05.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  TC TYPEDEF.
           05  TA PIC X(2).
       01  CR.
           05  CX TYPE TC.
           05  CY TYPE TC.
       PROCEDURE DIVISION.
           MOVE "AB" TO TA.
           STOP RUN.
      *>--- test
      *> id: g2002-cd-typedef-member-refs
      *> rules: [2002-GR-13.16.56.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> At 2002 the record description entries after a CD entry are
      *> ordinary data description entries (§2002:A.1.1.2), and
      *> §2002:13.14.2 SR14 limits TYPEDEF to a level-1 entry with no
      *> section restriction, so the type declarations TC and TD below
      *> are written under an output CD and TC types two groups of the
      *> CD record CR.
      *> §2002:13.16.56.3 GR1 - "The data-names of the items described
      *>   in these subordinate entries may be referenced only as
      *>   subordinate items of groups defined using the type-name."
      *>   and "If there is more than one such group, qualification
      *>   with the name of the group is necessary.": TA and TB, and
      *>   the condition-name TB-OK (a condition-name entry is part of
      *>   the type declaration), are reached as items of CX and CY,
      *>   qualified by the group name. CX and CY are distinct items:
      *>   line CX=AB CY=CD, line COND OK.
      *> §2002:13.16.56.3 GR1 - "any reference to a name that is the
      *>   same as a data-name in the subordinate entry is a reference
      *>   to another resource, if there is another resource with that
      *>   name": no group is defined using TD, so the unqualified TQ is
      *>   the working-storage TQ: line TQ=OTHR.
      *> §2002:13.16.56.3 GR3 - the subordinate descriptions are assumed
      *>   by CX and CY (2 + 2 positions each), so CR is 8 positions and
      *>   holds AB NO CD OK in order: lines CR LEN=08, CR=ABNOCDOK.
      *> Each leg fails if a member of a CD type declaration is not
      *> reachable through its group, if the two groups share storage,
      *> if the 88 is lost, or if TQ resolves to the member of TD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TDF01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TQ PIC X(4) VALUE "OTHR".
       01  W-LEN PIC 99.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  TC TYPEDEF.
           05  TA PIC X(2).
           05  TB PIC X(2).
               88  TB-OK VALUE "OK".
       01  TD TYPEDEF.
           05  TQ PIC X(2).
       01  CR.
           05  CX TYPE TC.
           05  CY TYPE TC.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "AB" TO TA OF CX OF CR
           MOVE "CD" TO TA OF CY
           MOVE "OK" TO TB OF CY
           MOVE "NO" TO TB OF CX
           DISPLAY "CX=" TA OF CX " CY=" TA OF CY
           IF TB-OK OF CY AND NOT TB-OK OF CX
               DISPLAY "COND OK"
           ELSE
               DISPLAY "COND BAD"
           END-IF
           DISPLAY "TQ=" TQ
           COMPUTE W-LEN = FUNCTION LENGTH(CR)
           DISPLAY "CR LEN=" W-LEN
           DISPLAY "CR=" CR
           GOBACK.
       END PROGRAM G2TDF01.
      *>--- test
      *> id: g2002-cd-typedef-name-no-storage
      *> rules: [2002-GR-13.16.56.3-2]
      *> portable: unverified
      *>---
      *> §2002:13.16.56.3 GR2 - "A type declaration has no storage
      *> associated with it." TC is a type declaration written under an
      *> output CD (§2002:A.1.1.2), so it is no record of the CD and
      *> names no data item: the MOVE to TC is refused. This refusal
      *> stands beside the accepted witness g2002-cd-typedef-no-storage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TDF04.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  TC TYPEDEF.
           05  TA PIC X(2).
       01  CR.
           05  CX TYPE TC.
       PROCEDURE DIVISION.
           MOVE "AB" TO TC.
           STOP RUN.
      *>--- test
      *> id: g2002-cd-typedef-no-storage
      *> rules: [2002-GR-13.16.56.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.56.3 GR2 - "A type declaration has no storage
      *>   associated with it." The type declaration TC is written
      *>   first under an output CD entry (§2002:A.1.1.2: the entries
      *>   after a CD are ordinary data description entries).
      *> §2002:A.1.2.2 SR9 - "Record description entries subordinate to
      *>   an output CD entry implicitly redefine the record area
      *>   established by the output CD entry." and "only the first
      *>   redefinition may contain VALUE clauses". TC has no storage,
      *>   so it is no redefinition of the record area: CR1 is the
      *>   first, and its VALUE clauses (on C1, and on TA as assumed by
      *>   CX per §2002:13.16.56.3 GR3) are permitted. They take effect
      *>   at the initial state (§2002:13.16.61.3 GR4): lines C1=V1 and
      *>   TA=TV. CR2 is the second redefinition of the same area, so C2
      *>   holds the four positions of CR1: line C2=V1TV.
      *> The program fails to compile if TC is given storage as a CD
      *> record (CR1 would then be a second redefinition with VALUE
      *> clauses), and the C2 line fails if the entry of TC occupied the
      *> record area or CR2 did not overlay CR1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TDF02.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  TC TYPEDEF.
           05  TA PIC X(2) VALUE "TV".
       01  CR1.
           05  C1 PIC X(2) VALUE "V1".
           05  CX TYPE TC.
       01  CR2.
           05  C2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "C1=" C1
           DISPLAY "TA=" TA OF CX
           DISPLAY "C2=" C2
           GOBACK.
       END PROGRAM G2TDF02.
      *>--- test
      *> id: g2-typedef-cd-record-assumes-clauses
      *> rules: [2002-GR-13.16.56.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.56.3 GR3 - "The GLOBAL clause applies to the scope
      *> of the type-name. All other data description clauses and
      *> subordinate data descriptions are assumed by data defined using
      *> the type-name."
      *> In 2002 data defined by a type-name may be a record under a CD
      *> (§2002:A.1.1 "The communication description entry is followed
      *> by none, one, or more record description entries"). CR is the
      *> only record of an output CD and is of TYPE GT, a GLOBAL group
      *> type declaration whose subordinates carry USAGE PACKED-DECIMAL,
      *> JUSTIFIED RIGHT and VALUE:
      *>  - subordinate descriptions assumed: G1, G2, G3 OF CR resolve;
      *>  - VALUE assumed: G3 OF CR is "VV" at initial state;
      *>  - JUSTIFIED assumed: "AB" MOVEd to the X(4) G2 is aligned at
      *>    the rightmost position, space filled (§2002:13.16.30.3 GR2)
      *>    -> "[  AB]";
      *>  - USAGE assumed: CR's length equals that of HW, the same three
      *>    entries written out by hand (a lost PACKED-DECIMAL would make
      *>    CR longer than HW);
      *>  - GLOBAL applies to the scope of the type-name: the contained
      *>    G2TDF06N declares NW TYPE GT, and NW assumes the same clauses
      *>    -> NG1 "0056", NG2 "[   C]", NG3 "VV".
      *> DERIVATION
      *>  "G3=VV"
      *>  MOVE 1234 TO G1, "AB" TO G2      -> "G1=1234 G2=[  AB]"
      *>  LEN(CR) = LEN(HW)                -> "CR LEN SAME AS HAND-CODED"
      *>  MOVE 56 TO an unsigned 9(4), "C" to a JUSTIFIED X(4)
      *>                                   -> "NG1=0056 NG2=[   C] NG3=VV"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TDF06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GT TYPEDEF GLOBAL.
           05  G1 PIC 9(4) USAGE PACKED-DECIMAL.
           05  G2 PIC X(4) JUSTIFIED RIGHT.
           05  G3 PIC X(2) VALUE "VV".
       01  HW.
           05  H1 PIC 9(4) USAGE PACKED-DECIMAL.
           05  H2 PIC X(4) JUSTIFIED RIGHT.
           05  H3 PIC X(2) VALUE "VV".
       01  LEN-CR PIC 99.
       01  LEN-HW PIC 99.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  CR TYPE GT.
       PROCEDURE DIVISION.
           DISPLAY "G3=" G3 OF CR.
           MOVE 1234 TO G1 OF CR.
           MOVE "AB" TO G2 OF CR.
           DISPLAY "G1=" G1 OF CR " G2=[" G2 OF CR "]".
           MOVE FUNCTION LENGTH(CR) TO LEN-CR.
           MOVE FUNCTION LENGTH(HW) TO LEN-HW.
           IF LEN-CR = LEN-HW
               DISPLAY "CR LEN SAME AS HAND-CODED"
           ELSE
               DISPLAY "CR LEN " LEN-CR " HW LEN " LEN-HW
           END-IF.
           CALL "G2TDF06N".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TDF06N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NW TYPE GT.
       PROCEDURE DIVISION.
           MOVE 56 TO G1 OF NW.
           MOVE "C" TO G2 OF NW.
           DISPLAY "NG1=" G1 OF NW " NG2=[" G2 OF NW "] NG3=" G3 OF NW.
           GOBACK.
       END PROGRAM G2TDF06N.
       END PROGRAM G2TDF06.
      *>--- test
      *> id: g2002-cd-typedef-strong-elementary
      *> rules: [2002-SR-13.16.56.2-1]
      *> portable: unverified
      *>---
      *> §2002:13.16.56.2 SR1 - "If the subject of the entry is an
      *> elementary item, the STRONG phrase shall not be specified."
      *> At 2002 the record description entries after a CD entry are
      *> ordinary data description entries (§2002:A.1.1.2) and TYPEDEF
      *> is admitted in any level-1 entry (§2002:13.14.2 SR14), so the
      *> rule governs a type declaration written under a CD: T2 is an
      *> elementary type declaration with STRONG and is refused. The
      *> accepted form (a TYPEDEF under a CD without STRONG) runs in
      *> g2002-cd-typedef-member-refs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TDF03.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  T2 TYPEDEF STRONG PIC X(2).
       01  CR PIC X(2).
       PROCEDURE DIVISION.
           MOVE "AB" TO CR.
           STOP RUN.
