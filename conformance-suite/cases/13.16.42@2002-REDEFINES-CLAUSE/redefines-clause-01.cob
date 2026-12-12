      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-redefines-cd-after-picture
      *> rules: [2002-SR-13.16.42.2-1]
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR1: "The REDEFINES clause shall immediately follow
      *> the entry-name clause". In a record under an output CD (REDEFINES is
      *> legal below level 1 there, §2002:13.16.42.2 SR4) C2 writes PICTURE
      *> between its name and REDEFINES, and is refused. Fails if clause
      *> placement is screened only outside the communication section.
      *> Accepted control: g2-redefines-cd-entry-rules.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RDF21.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 C1 PIC X(4).
           05 C2 PIC X(4) REDEFINES C1.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
      *>--- test
      *> id: g2-redefines-cd-entry-rules
      *> rules: [2002-SR-13.16.42.2-1, 2002-SR-13.16.42.2-2, 2002-SR-13.16.42.2-5, 2002-SR-13.16.42.2-6, 2002-SR-13.16.42.2-7, 2002-SR-13.16.42.2-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> The accepted forms of the REDEFINES entry rules of
      *> §2002:13.16.42.2 in a record description under an output CD, where
      *> 2002 allows a REDEFINES below level 1 (§2002:13.16.42.2 SR4 "This
      *> clause shall not be specified in level 1 entries in the
      *> communication section"; §2002:A.1.2.2 SR9). Each leg is a legal
      *> entry the compiler must accept and lay over data-name-2's storage
      *> (§2002:13.16.42.3 GR1), so a wrong refusal fails the compile and a
      *> wrong binding fails the line.
      *> SR1 "The REDEFINES clause shall immediately follow the entry-name
      *> clause; if the entry-name clause is not specified, the REDEFINES
      *> clause shall immediately follow the level-number": C1R, C1S, QR,
      *> T2, AR and BR write REDEFINES right after the name; the unnamed
      *> 05 entry writes it right after the level-number (FILLER assumed,
      *> §2002:13.16.18.2 SR1). Refused forms: g2-redefines-cd-after-picture.
      *> SR2 "The level-numbers of data-name-2 and the subject of the entry
      *> shall be identical": 05 over 05 (C1R, C1S, QR) and 10 over 10
      *> (T2, AR, BR). Refused: g2-redefines-cd-level-mismatch, -88.
      *> SR5 "No entry having a level-number numerically lower than the
      *> level-number of data-name-2 may occur between": Q1 and Q2 (level
      *> 10, higher than Q's 05) stand between Q and QR; QR=ABCD.
      *> Refused: g2-redefines-cd-lower-level-between.
      *> SR6 "data-name-2 may be subordinate to an item whose data
      *> description entry contains an OCCURS clause ... shall not be
      *> subscripted": T2 REDEFINES T1 under OCCURS 2, unsubscripted; each
      *> occurrence redefines its own T1: T2(1)T2(2)=7856. Refused:
      *> g2-redefines-cd-target-occurs, -subscripted, -odo.
      *> SR7 "Data-name-2 shall not be qualified. NOTE If data-name-2 is not
      *> unique, no ambiguity of reference exists because of the required
      *> placement": A is defined in GA and in GB; AR and BR name A bare
      *> and each binds the A just above it: AR=12 BR=34. Refused:
      *> g2-redefines-cd-qualified.
      *> SR8 "Multiple redefinitions of the same storage area shall each
      *> specify as data-name-2 the data-name of the entry that originally
      *> defined the area": C1R, C1S and the unnamed entry all name C1.
      *> ADD 1 TO C1R over "0012" leaves C1=0013 and C1S2=13. Refused:
      *> g2-redefines-cd-of-redefinition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RDF20.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 C1  PIC X(4).
           05 C1R REDEFINES C1 PIC 9(4).
           05 C1S REDEFINES C1.
              10 C1S1 PIC XX.
              10 C1S2 PIC XX.
           05 REDEFINES C1 PIC X(4).
           05 Q.
              10 Q1 PIC XX.
              10 Q2 PIC XX.
           05 QR REDEFINES Q PIC X(4).
           05 T OCCURS 2.
              10 T1 PIC XX.
              10 T2 REDEFINES T1 PIC 99.
           05 GA.
              10 A  PIC XX.
              10 AR REDEFINES A PIC 99.
           05 GB.
              10 A  PIC XX.
              10 BR REDEFINES A PIC 99.
       PROCEDURE DIVISION.
           MOVE "0012" TO C1
           ADD 1 TO C1R
           DISPLAY "C1=" C1
           DISPLAY "C1S2=" C1S2
           MOVE "AB" TO Q1
           MOVE "CD" TO Q2
           DISPLAY "QR=" QR
           MOVE "78" TO T1(1)
           MOVE "56" TO T1(2)
           DISPLAY "T2=" T2(1) T2(2)
           MOVE "12" TO A OF GA
           MOVE "34" TO A OF GB
           DISPLAY "AR=" AR " BR=" BR
           GOBACK.
       END PROGRAM G2RDF20.
      *>--- test
      *> id: g2-redefines-cd-value-in-subject
      *> rules: [2002-SR-13.16.42.2-10]
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR10: "Neither this entry nor any entry subordinate
      *> to it shall contain a VALUE clause, unless that VALUE clause is
      *> specified in an entry with the level-number 88." C2, the subject of a
      *> REDEFINES in a record under a CD, carries a VALUE clause and is
      *> refused. Fails if the VALUE placement check skips the communication
      *> section. Accepted control (88 under a redefinition):
      *> g2-redefines-cd-record-storage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RDF10.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 C1 PIC X(4).
           05 C2 REDEFINES C1 PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
      *>--- test
      *> id: g2-redefines-cd-value-subordinate
      *> rules: [2002-SR-13.16.42.2-10]
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR10: "Neither this entry nor any entry subordinate
      *> to it shall contain a VALUE clause, unless that VALUE clause is
      *> specified in an entry with the level-number 88." C3, subordinate to the
      *> redefining group C2 in a record under a CD, carries a VALUE clause at
      *> level 10 (not 88) and is refused. Fails if only the subject entry
      *> itself is checked. Accepted control: g2-redefines-cd-record-storage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RDF11.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 C1 PIC X(4).
           05 C2 REDEFINES C1.
              10 C3 PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
      *>--- test
      *> id: g2-redefines-cd-pointer-subject
      *> rules: [2002-SR-13.16.42.2-13]
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR13: "The REDEFINES clause shall not be specified
      *> for a data item of class object or pointer or a strongly-typed group
      *> item." B, a USAGE POINTER subject of a REDEFINES in a record under a
      *> CD, is refused by the REDEFINES rule (the entry also violates the USAGE
      *> level rule §2002:13.16.58.2 SR13, a second diagnosis on the same
      *> entry). Fails if the class screen of the REDEFINES subject skips the
      *> communication section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RDF13.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 A PIC X(8).
           05 B REDEFINES A USAGE POINTER.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
      *>--- test
      *> id: g2-redefines-cd-pointer-object
      *> rules: [2002-SR-13.16.42.2-14]
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR14: "Data-name-2 shall not be of class object or
      *> pointer, a strongly-typed group item, or an item subordinate to a
      *> strongly-typed group item." B REDEFINES A, where A is a USAGE POINTER
      *> item in a record under a CD, is refused by the REDEFINES rule (A also
      *> draws the USAGE level rule §2002:13.16.58.2 SR13). Fails if the class
      *> screen of data-name-2 skips the communication section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RDF15.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 A USAGE POINTER.
           05 B REDEFINES A PIC X(8).
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
      *>--- test
      *> id: g2-redefines-cd-strong-object
      *> rules: [2002-SR-13.16.42.2-14]
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR14: "Data-name-2 shall not be of class object or
      *> pointer, a strongly-typed group item, or an item subordinate to a
      *> strongly-typed group item." H REDEFINES G, where G is typed by the
      *> strong type ST in a record under a CD, is refused. Fails if a
      *> strongly-typed data-name-2 is admitted in the communication section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RDF16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05 S1 PIC XX.
           05 S2 PIC XX.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 G TYPE ST.
           05 H REDEFINES G PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
      *>--- test
      *> id: g2-redefines-cd-misaligned
      *> rules: [2002-SR-13.16.42.2-15]
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR15: "The description of the subject of the entry
      *> shall be such that its required alignment is the same as the alignment
      *> of the data item referenced by data-name-2." B (8 bits, USAGE BIT)
      *> starts at the fifth bit of the record, after the 4-bit A; C REDEFINES
      *> B is alphanumeric, whose character position starts on a byte, so its
      *> required alignment differs from B's and the entry is refused. C is not
      *> larger than B (8 bits each), so SR9 is not what refuses it. Fails if
      *> the alignment check skips the communication section. Accepted control
      *> (bit item over bit item at one alignment):
      *> g2-redefines-cd-record-storage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RDF17.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 A PIC 1(4) USAGE BIT.
           05 B PIC 1(8) USAGE BIT.
           05 C REDEFINES B PIC X.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
      *>--- test
      *> id: g2-redefines-cd-88
      *> rules: [2002-SR-13.16.42.2-2]
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR2: the level-numbers "shall not be 66 or 88". In a
      *> record under an output CD, the level-88 entry K2 writes REDEFINES K1
      *> (also level 88) and is refused. Fails if a level-88 REDEFINES is
      *> accepted in the communication section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RDF23.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 C1 PIC X.
              88 K1 VALUE "A".
              88 K2 REDEFINES K1 VALUE "B".
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
      *>--- test
      *> id: g2-redefines-cd-level-mismatch
      *> rules: [2002-SR-13.16.42.2-2]
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR2: "The level-numbers of data-name-2 and the
      *> subject of the entry shall be identical". In a record under an output
      *> CD, C2 at level 5 names C1 at level 10 and is refused. No entry
      *> stands between C1 and C2, so the refusal is SR2's, not SR5's. Fails
      *> if the level-number comparison is skipped in the communication
      *> section. Accepted control: g2-redefines-cd-entry-rules.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RDF22.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 G1.
              10 C1 PIC X(4).
           05 C2 REDEFINES C1 PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
      *>--- test
      *> id: g2-redefines-cd-level-01
      *> rules: [2002-SR-13.16.42.2-4]
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR4 - "This clause shall not be specified in
      *> level 1 entries in the communication section." CREC-B is a level 1
      *> record description entry under the input CD CDIN and carries
      *> REDEFINES CREC-A, so the entry is refused at its line. Every other
      *> rule of 13.16.42.2 holds (same level 01, same size, no VALUE, no
      *> OCCURS), so only SR4 can reject it. The accepted controls are
      *> g2-redefines-cd-record-storage (REDEFINES below level 1 in a CD
      *> record, legal) and the second 01 entry without REDEFINES, which
      *> implicitly redefines the CD area. Fails if the level-1 REDEFINES is
      *> accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RDF30.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           MESSAGE COUNT IS MC.
       01  CREC-A.
           05 CA1 PIC X(10).
           05 FILLER PIC X(77).
       01  CREC-B REDEFINES CREC-A.
           05 CB1 PIC 9(10).
           05 FILLER PIC X(77).
       PROCEDURE DIVISION.
           MOVE "1234567890" TO CA1
           DISPLAY CB1
           STOP RUN.
      *>--- test
      *> id: g2-redefines-cd-lower-level-between
      *> rules: [2002-SR-13.16.42.2-5]
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR5: "No entry having a level-number numerically
      *> lower than the level-number of data-name-2 may occur between the data
      *> description entries of data-name-2 and the subject of the entry". In
      *> a record under an output CD, the level-5 redefinition G2 REDEFINES
      *> G1, which defines no new storage area (so §2002:13.16.42.2 SR11 is
      *> not broken too), stands between C1 (level 10) and C2 REDEFINES C1
      *> (level 10); C2 is refused. Fails if the lower-level check is skipped
      *> in the communication section.
      *> Accepted control (higher levels between): g2-redefines-cd-entry-rules.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RDF24.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 G1.
              10 C1 PIC X(4).
           05 G2 REDEFINES G1.
              10 C2 REDEFINES C1 PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
