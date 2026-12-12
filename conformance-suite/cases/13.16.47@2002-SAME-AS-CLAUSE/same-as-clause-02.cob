      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-same-as-cd-occurs-target
      *> rules: [2002-SR-13.16.47.2-5]
      *> portable: unverified
      *>---
      *> §2002:13.16.47.2 SR5 - "The description of data-name-1 shall
      *> not contain an OCCURS clause." The subject X sits in a record
      *> description entry under an output CD (§2002:A.1.1.2); its
      *> data-name-1, WE, is a working-storage item whose own
      *> description contains OCCURS 2, so the entry is refused
      *> (COBOL1556). Fails if the compiler accepts it in the
      *> communication section. The accepted form (OCCURS only below
      *> data-name-1) is g2-same-as-cd-occurs-subordinate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SAC02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WT.
           05 WE PIC X OCCURS 2.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           TEXT LENGTH IS TL
           STATUS KEY IS SK.
       01  CR.
           05 X SAME AS WE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: pb5606-same-as-communication-item
      *> rules: [2002-SR-13.16.47.2-7]
      *> portable: unverified
      *>---
      *> kb/Work PB5606. §2002:13.16.47.2 SR7: "Data-name-1 shall reference an
      *> elementary item or a level 1 group item described in the file,
      *> working-storage, local-storage, or linkage section." C2 is described
      *> in a CD record, in the communication section, so C1 SAME AS C2 is
      *> refused (COBOL1556). Control: pb5606-same-as-section-list.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5606D.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 C1 SAME AS C2.
           05 C2 PIC X(4).
       PROCEDURE DIVISION.
           MOVE "ABCD" TO C1
           STOP RUN.
      *>--- test
      *> id: pb5606-same-as-section-list
      *> rules: [2002-SR-13.16.47.2-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5606. §2002:13.16.47.2 SR7: "Data-name-1 shall reference an
      *> elementary item or a level 1 group item described in the file,
      *> working-storage, local-storage, or linkage section." A CD record
      *> entry may copy a working-storage description: C1 SAME AS W1B takes
      *> PIC X(4) from W1B, so MOVE "ABCD" TO C1 stores all four characters.
      *> The communication-section target is refused
      *> (pb5606-same-as-communication-item). Why it can fail: the legal
      *> target is refused for the CD it sits beside, or the copy loses its
      *> description (C1 shows fewer than four characters).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5606C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1B PIC X(4).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 C1 SAME AS W1B.
       PROCEDURE DIVISION.
           MOVE "ABCD" TO C1
           DISPLAY C1.
           GOBACK.
       END PROGRAM PB5606C.
      *>--- test
      *> id: g2-same-as-77-elementary
      *> rules: [2002-SR-13.16.47.2-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.47.2 SR8 - "If the subject of the entry is a level 77
      *> item, data-name-1 shall reference an elementary item." E1 is an
      *> elementary PIC X(3) item, so 77 E2 SAME AS E1 is legal and, by
      *> §2002:13.16.47.3 GR1, E2 is as though PIC X(3) were coded: it holds
      *> "ABC" and FUNCTION LENGTH(E2) is 3 (§2002:15.39.3 RV3). The control
      *> for g2-same-as-77-group (77 SAME AS a group, refused); it fails if
      *> the legal elementary target is refused or the copy loses its size.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SA771.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  E1 PIC X(3) VALUE "ABC".
       77  E2 SAME AS E1.
       77  N1 PIC 9.
       PROCEDURE DIVISION.
           MOVE E1 TO E2
           MOVE FUNCTION LENGTH(E2) TO N1
           DISPLAY "[" E2 "] " N1.
           GOBACK.
       END PROGRAM G2SA771.
      *>--- test
      *> id: g2-same-as-77-group
      *> rules: [2002-SR-13.16.47.2-8]
      *> portable: unverified
      *>---
      *> §2002:13.16.47.2 SR8 - "If the subject of the entry is a level 77
      *> item, data-name-1 shall reference an elementary item." WG is a
      *> level 1 group item, which SR7 alone would admit; the subject X is a
      *> level 77 item, so SR8 refuses it (COBOL1555). The accepted control
      *> is g2-same-as-77-elementary.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SA772.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WG.
           05 WG1 PIC X.
       77  X SAME AS WG.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
