      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-renames-cd-record
      *> rules: [2002-GR-13.16.43.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.3 GR1: "When the THROUGH phrase is not specified, all
      *> of the data attributes of data-name-2 become the data attributes of
      *> data-name-1 and the storage area occupied by data-name-2 becomes the
      *> storage area occupied by data-name-1." At 2002 a 66 entry may follow a
      *> record under a CD (§2002:13.16.43.2 SR3 names "the associated level
      *> 01, FD, CD, or SD entries"). Expected lines: C2N reads C2's content,
      *> C2N=BBB; FUNCTION LENGTH(C2N) is C2's 3 positions, LEN=03; MOVE "XYZW"
      *> TO C2N is an alphanumeric move into C2's 3 positions, so C2=XYZ, with
      *> the neighbours C1=AA and C3=CC untouched (C2N's storage is exactly
      *> C2's), and the record reads REC=AAXYZCC007; C4N takes C4's numeric
      *> attributes, so MOVE 7 TO C4N then ADD 1 TO C4N leaves C4=008. A leg
      *> fails if the 66 entry gets storage or attributes of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REN05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 99.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 C1 PIC X(2).
           05 C2 PIC X(3).
           05 C3 PIC X(2).
           05 C4 PIC 9(3).
       66  C2N RENAMES C2.
       66  C4N RENAMES C4.
       PROCEDURE DIVISION.
           MOVE "AA" TO C1
           MOVE "BBB" TO C2
           MOVE "CC" TO C3
           MOVE 7 TO C4
           DISPLAY "C2N=" C2N
           MOVE FUNCTION LENGTH(C2N) TO N
           DISPLAY "LEN=" N
           MOVE "XYZW" TO C2N
           DISPLAY "C2=" C2
           DISPLAY "C1=" C1
           DISPLAY "C3=" C3
           DISPLAY "REC=" CDREC
           MOVE 7 TO C4N
           ADD 1 TO C4N
           DISPLAY "C4=" C4
           GOBACK.
       END PROGRAM G2REN05.
      *>--- test
      *> id: g2-renames-thru-cd-and-ws
      *> rules: [2002-SR-13.16.43.2-1, 2002-SR-13.16.43.2-2, 2002-SR-13.16.43.2-4, 2002-SR-13.16.43.2-10, 2002-GR-13.16.43.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR1 - "Any number of RENAMES entries may be
      *> written for a record": three 66 entries follow one working-
      *> storage record and three follow one record under a CD (a
      *> CD's records are record description entries, §2002:A.1.1;
      *> SR3 names CD among the qualifiers of data-name-1).
      *> §2002:13.16.43.3 GR2 - a THROUGH entry "defines an alphanumeric
      *> group item that includes all elementary items starting with
      *> data-name-2" (or the first elementary item of a group) "and
      *> concluding with" data-name-3 (or "the last elementary item in
      *> data-name-3"). The legal forms of SR2 (entries immediately
      *> after the record), SR4 (two different names in the same
      *> record) and SR10 (data-name-3 begins at or after and ends after
      *> data-name-2) are each written here and must be accepted.
      *> Every cite.py --check above is OK.
      *> DERIVATION. Each record is G1(A1 X2, A2 9(2)) B1 X3
      *> G3(C1 X2, C2 X2) D1 X5 = 16 characters, filled with "*"
      *> then set to AB 12 BBB CC DD.
      *>   AL  = G1 THRU G3 = A1..C2 = "AB12BBBCCDD", 11 characters.
      *>   R12 = A1 THRU B1         = "AB12BBB", 7 characters.
      *>   RB2 = B1 THRU C2         = "BBBCCDD", 7 characters.
      *> AL is an alphanumeric group, so MOVE "XY" TO AL stores XY and
      *> nine spaces in A1..C2 and leaves D1 "*****": the record reads
      *> "XY         *****". A leg fails if a range starts or ends at
      *> the wrong item, if the alias is not a group (no space fill,
      *> or D1 changed), or if an entry under the CD is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REN01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L2 PIC 99.
       01  WREC.
           05 WG1.
              10 WA1 PIC X(2).
              10 WA2 PIC 9(2).
           05 WB1 PIC X(3).
           05 WG3.
              10 WC1 PIC X(2).
              10 WC2 PIC X(2).
           05 WD1 PIC X(5).
       66  WAL RENAMES WG1 THRU WG3.
       66  WR12 RENAMES WA1 THROUGH WB1.
       66  WRB2 RENAMES WB1 THRU WC2.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 G1.
              10 A1 PIC X(2).
              10 A2 PIC 9(2).
           05 B1 PIC X(3).
           05 G3.
              10 C1 PIC X(2).
              10 C2 PIC X(2).
           05 D1 PIC X(5).
       66  AL RENAMES G1 THRU G3.
       66  R12 RENAMES A1 THROUGH B1.
       66  RB2 RENAMES B1 THRU C2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ALL "*" TO WREC
           MOVE "AB" TO WA1 MOVE 12 TO WA2 MOVE "BBB" TO WB1
           MOVE "CC" TO WC1 MOVE "DD" TO WC2
           MOVE FUNCTION LENGTH(WAL) TO L2
           DISPLAY "WAL=[" WAL "] L=" L2
           MOVE FUNCTION LENGTH(WR12) TO L2
           DISPLAY "WR12=[" WR12 "] L=" L2
           MOVE FUNCTION LENGTH(WRB2) TO L2
           DISPLAY "WRB2=[" WRB2 "] L=" L2
           MOVE "XY" TO WAL
           DISPLAY "WREC=[" WREC "]"
           MOVE ALL "*" TO CDREC
           MOVE "AB" TO A1 MOVE 12 TO A2 MOVE "BBB" TO B1
           MOVE "CC" TO C1 MOVE "DD" TO C2
           MOVE FUNCTION LENGTH(AL) TO L2
           DISPLAY "AL=[" AL IN CDOUT "] L=" L2
           MOVE FUNCTION LENGTH(R12) TO L2
           DISPLAY "R12=[" R12 "] L=" L2
           MOVE FUNCTION LENGTH(RB2) TO L2
           DISPLAY "RB2=[" RB2 "] L=" L2
           MOVE "XY" TO AL
           DISPLAY "CDREC=[" CDREC "]"
           GOBACK.
       END PROGRAM G2REN01.
      *>--- test
      *> id: g2-renames-cd-thru-precedes
      *> rules: [2002-SR-13.16.43.2-10]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR10 - "The beginning of the storage area
      *> described by data-name-3 shall not precede the beginning of the
      *> storage area described by data-name-2." B THRU A, where A begins
      *> before B, in a record under a CD: refused.
      *> cite.py --check of the quoted rule: OK. Refused at --std 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RENNA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 A PIC XX.
           05 B PIC XX.
           05 C PIC XX.
       66  AB RENAMES B THRU A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: g2-renames-cd-thru-subordinate
      *> rules: [2002-SR-13.16.43.2-10]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR10 - "The end of the storage area described by
      *> data-name-3 shall follow the end of the storage area described by
      *> data-name-2." G THRU B, where B is subordinate to G and ends with
      *> it (the NOTE), in a record under a CD: refused.
      *> cite.py --check of the quoted rule: OK. Refused at --std 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RENNB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 G.
              10 A PIC XX.
              10 B PIC XX.
           05 C PIC XX.
       66  AB RENAMES G THRU B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: g2-renames-cd-after-other-record
      *> rules: [2002-SR-13.16.43.2-2]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR2 - "All RENAMES entries referring to data items
      *> within a given record shall immediately follow the last data
      *> description entry of the associated record description entry."
      *> R renames A1 of record A but is written after record B, so it does
      *> not immediately follow A's last entry: the program is refused.
      *> Fails if the compiler accepts a 66 entry separated from its record
      *> by another record under a CD (§2002:A.1.1 records).
      *> cite.py --check of the quoted rule: OK. Refused at --std 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RENN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  A.
           05 A1 PIC X(2).
           05 A2 PIC X(2).
       01  B PIC X(2).
       66  R RENAMES A1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: g2-renames-cd-occurs-operand
      *> rules: [2002-SR-13.16.43.2-3]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR3 - "Neither data-name-2 nor data-name-3 may
      *> have an OCCURS clause in its data description entry nor be
      *> subordinate to an item that has an OCCURS clause in its data
      *> description entry." In the record CREC under CD CDIN, data-name-3
      *> CT carries OCCURS 2, so the 66 entry is refused at its line. The
      *> range CA THRU CT is otherwise legal (fixed size, elementary
      *> alphanumeric items, CT ends after CA). The subordinate-to-OCCURS
      *> leg is g2-renames-occurs-ancestor; the accepted control is
      *> g2-renames-qualified-by-record. Fails if the entry is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REN22.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           MESSAGE COUNT IS MC.
       01  CREC.
           05 CA PIC X(3).
           05 CT PIC X(2) OCCURS 2.
           05 CZ PIC X(80).
       66  RX RENAMES CA THRU CT.
       PROCEDURE DIVISION.
           DISPLAY CA
           STOP RUN.
      *>--- test
      *> id: g2-renames-dn1-qualifier
      *> rules: [2002-SR-13.16.43.2-3]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR3 - "Data-name-1 shall not be used as a
      *> qualifier." RX renames CA THRU CB of the CD record CREC; the
      *> reference CA OF RX uses data-name-1 as a qualifier of CA, an item
      *> inside its range, and is refused at that line (the DISPLAY). The
      *> accepted control is g2-renames-qualified-by-record (RX itself
      *> qualified by CREC and CDIN). Fails if CA OF RX is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REN21.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           MESSAGE COUNT IS MC.
       01  CREC.
           05 CA PIC X(3).
           05 CB PIC X(3).
           05 CZ PIC X(81).
       66  RX RENAMES CA THRU CB.
       PROCEDURE DIVISION.
           MOVE "AAA" TO CA
           DISPLAY CA OF RX
           STOP RUN.
      *>--- test
      *> id: g2-renames-occurs-ancestor
      *> rules: [2002-SR-13.16.43.2-3]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR3 - "Neither data-name-2 nor data-name-3 may
      *> have an OCCURS clause in its data description entry nor be
      *> subordinate to an item that has an OCCURS clause in its data
      *> description entry." Data-name-2 E1 has no OCCURS clause of its own
      *> but is subordinate to T, which has OCCURS 3; the 66 entry is
      *> refused at its line. The OCCURS-operand leg is
      *> g2-renames-cd-occurs-operand. Fails if the entry is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REN23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WREC.
           05 T OCCURS 3.
              10 E1 PIC X(2).
           05 W2 PIC X(4).
       66  RX RENAMES E1 THRU W2.
       PROCEDURE DIVISION.
           DISPLAY W2
           STOP RUN.
      *>--- test
      *> id: g2-renames-qualified-by-record
      *> rules: [2002-SR-13.16.43.2-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR3 - "Data-name-1 may be qualified only by the
      *> names of the associated level 01, FD, CD, or SD entries." Four
      *> level-66 entries share the name RX, one after a record of each
      *> kind: FREC under FD F1, SREC under SD S1, WREC in working storage
      *> and CREC under CD CDIN. Each RX is referenced once by its 01 name
      *> and, where there is one, once by its FD, SD or CD name; RX alone
      *> would be ambiguous, so every reference resolves only if that
      *> qualifier is admitted. Expected lines, from §2002:13.16.43.3 GR2
      *> ("data-name-1 defines an alphanumeric group item that includes all
      *> elementary items starting with data-name-2 ... and concluding with
      *> data-name-3") and GR1 (RENAMES without THRU takes data-name-2's
      *> attributes and storage):
      *>   CD=AAABBB and C1=AAABBB - RX OF CDIN and RX OF CREC are CA THRU
      *>     CB of CREC, which holds AAABBBCCC in its first 9 positions;
      *>   WS=WWW - RX OF WREC is WA, which holds WWW;
      *>   FD=05 and F1=05 - RX OF F1 and RX OF FREC are FA (2) THRU FB (3);
      *>   SD=07 and S1=07 - RX OF S1 and RX OF SREC are SA (4) THRU SB (3).
      *> The file and sort records are measured with FUNCTION LENGTH
      *> (§2002:15.39 returns the length of the argument), so no file is
      *> opened. A leg fails if a qualifier is refused, or if a reference
      *> resolves to another record's RX (the lengths 3, 5, 6 and 7 differ).
      *> The prohibitions of SR3 are refused in g2-renames-dn1-qualifier,
      *> g2-renames-cd-occurs-operand and g2-renames-occurs-ancestor.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REN20.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G2REN20.DAT".
           SELECT S1 ASSIGN TO "G2REN20.SRT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  FREC.
           05 FA PIC X(2).
           05 FB PIC X(3).
       66  RX RENAMES FA THRU FB.
       SD  S1.
       01  SREC.
           05 SA PIC X(4).
           05 SB PIC X(3).
       66  RX RENAMES SA THRU SB.
       WORKING-STORAGE SECTION.
       01  N PIC 99.
       01  WREC.
           05 WA PIC X(3).
       66  RX RENAMES WA.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           MESSAGE COUNT IS MC.
       01  CREC.
           05 CA PIC X(3).
           05 CB PIC X(3).
           05 CC PIC X(3).
           05 CZ PIC X(78).
       66  RX RENAMES CA THRU CB.
       PROCEDURE DIVISION.
           MOVE "AAA" TO CA
           MOVE "BBB" TO CB
           MOVE "CCC" TO CC
           MOVE "WWW" TO WA
           DISPLAY "CD=" RX OF CDIN
           DISPLAY "C1=" RX OF CREC
           DISPLAY "WS=" RX OF WREC
           MOVE FUNCTION LENGTH(RX OF F1) TO N
           DISPLAY "FD=" N
           MOVE FUNCTION LENGTH(RX OF FREC) TO N
           DISPLAY "F1=" N
           MOVE FUNCTION LENGTH(RX OF S1) TO N
           DISPLAY "SD=" N
           MOVE FUNCTION LENGTH(RX OF SREC) TO N
           DISPLAY "S1=" N
           GOBACK.
       END PROGRAM G2REN20.
      *>--- test
      *> id: g2-renames-cd-same-name
      *> rules: [2002-SR-13.16.43.2-4]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR4 - data-name-2 and data-name-3 "shall not be
      *> the same data-name". A1 THRU A1 under a CD record is refused.
      *> cite.py --check of the quoted rule: OK. Refused at --std 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RENN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  A.
           05 A1 PIC X(2).
           05 A2 PIC X(2).
       66  R RENAMES A1 THRU A1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: g2-renames-cd-two-records
      *> rules: [2002-SR-13.16.43.2-4]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR4 - data-name-2 and data-name-3 "shall be names
      *> of elementary items or groups of elementary items in the same
      *> record". A1 (record A) THRU B1 (record B), both records under one
      *> CD, is refused.
      *> cite.py --check of the quoted rule: OK. Refused at --std 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RENN3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  A.
           05 A1 PIC X(2).
           05 A2 PIC X(2).
       01  B.
           05 B1 PIC X(2).
       66  R RENAMES A1 THRU B1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: g2-renames-ws-same-name
      *> rules: [2002-SR-13.16.43.2-4]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR4 - data-name-2 and data-name-3 "shall not be
      *> the same data-name". A1 THRU A1 in a working-storage record is
      *> refused.
      *> cite.py --check of the quoted rule: OK. Refused at --std 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RENN4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05 A1 PIC X(2).
           05 A2 PIC X(2).
       66  R RENAMES A1 THRU A1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
