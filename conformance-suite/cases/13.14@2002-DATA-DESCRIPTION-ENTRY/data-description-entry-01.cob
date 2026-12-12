      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-dde-cd-implied-national-group
      *> rules: [2002-GR-13.14.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.14.3 GR2 - a group subordinate to a national group
      *> with no GROUP-USAGE clause has GROUP-USAGE NATIONAL implied.
      *> G1 sits under CDREC GROUP-USAGE NATIONAL in a record after a
      *> CD. As a national group (§2002:13.16.27.3 GR2) G1 is moved as
      *> an elementary national item (§2002:14.8.24.3 GR2), so "AB"
      *> pads N2 with national spaces; FUNCTION LENGTH counts it in
      *> national character positions (§2002:15.39.3 RV2): 4. Were G1
      *> an alphanumeric group, the move would pad with alphanumeric
      *> spaces and LENGTH would count alphanumeric positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE11.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LEN-G1 PIC 99.
       01  LEN-N1 PIC 99.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC GROUP-USAGE NATIONAL.
           05 G1.
              10 N1 PIC N(2).
              10 N2 PIC N(2).
       PROCEDURE DIVISION.
           MOVE "AB" TO G1
           IF N2 = SPACES DISPLAY "N2 SPACES"
           ELSE DISPLAY "N2 NOT SPACES" END-IF
           MOVE FUNCTION LENGTH(G1) TO LEN-G1
           MOVE FUNCTION LENGTH(N1) TO LEN-N1
           DISPLAY "LEN-G1=" LEN-G1 " LEN-N1=" LEN-N1
           GOBACK.
       END PROGRAM G2DDE11.
      *>--- test
      *> id: g2-dde-cd-condition-name-values
      *> rules: [2002-GR-13.14.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.14.3 GR3 - "Format 3 contains the name of the
      *> condition and the value, values, or range of values associated
      *> with the condition-name." One condition-name of each kind on
      *> A1 in a record after a CD, tested by condition-name conditions
      *> (§2002:8.8.4.1.4.2 GR1 and GR3) and set by SET TO TRUE,
      *> which stores the first literal (§2002:14.8.35.3 GR5). A value
      *> not associated, or a range that excludes an end value, flips
      *> a Y/N below.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE12.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FLAGS.
           05 FY PIC X.
           05 FR PIC X.
           05 FL PIC X.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 A1 PIC X(3).
              88 A1-YES VALUE "YES".
              88 A1-RANGE VALUE "AAA" THRU "CZZ".
              88 A1-LIST VALUES "ONE" "TWO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "YES" TO A1
           PERFORM SHOW-IT
           MOVE "BBB" TO A1
           PERFORM SHOW-IT
           MOVE "CZZ" TO A1
           PERFORM SHOW-IT
           MOVE "TWO" TO A1
           PERFORM SHOW-IT
           SET A1-LIST TO TRUE
           PERFORM SHOW-IT
           GOBACK.
       SHOW-IT.
           MOVE "NNN" TO FLAGS
           IF A1-YES MOVE "Y" TO FY END-IF
           IF A1-RANGE MOVE "Y" TO FR END-IF
           IF A1-LIST MOVE "Y" TO FL END-IF
           DISPLAY "A1=" A1 " YES=" FY " RANGE=" FR " LIST=" FL.
       END PROGRAM G2DDE12.
      *>--- test
      *> id: g2-dde-cd-level-50
      *> rules: [2002-SR-13.14.2-1]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR1 - "Level-number may be 77 or 1 through 49."
      *> Refusal beside the accepted g2-dde-cd-record-levels: level 50
      *> in a record description entry after a CD is outside 1-49
      *> (also §2002:13.16.31.2 SR2). Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE02.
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
              50 A50 PIC X.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-dde-cd-record-levels
      *> rules: [2002-SR-13.14.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR1 - "Level-number may be 77 or 1 through 49."
      *> The permitted levels are written and run: 77 in working
      *> storage, 1 and 49 there, and 1, 5 and 49 in a record
      *> description entry after a CD (§2002:A.1.1: the CD entry is
      *> followed by record description entries, which are data
      *> description entries). A refused 77, 49 or CD record fails the
      *> compile; a wrong hierarchy for 49 shows in the CDREC line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  W77 PIC X.
       01  W01.
           49 W49 PIC X.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 G1.
              49 A49 PIC X.
           05 A5 PIC X.
       PROCEDURE DIVISION.
           MOVE "W" TO W77
           MOVE "V" TO W49
           MOVE "Q" TO A49
           MOVE "P" TO A5
           DISPLAY "CDREC=[" CDREC "] G1=[" G1 "]"
           DISPLAY "W77=[" W77 "] W01=[" W01 "]"
           GOBACK.
       END PROGRAM G2DDE01.
      *>--- test
      *> id: g2-dde-cd-value-on-index
      *> rules: [2002-SR-13.14.2-10]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR10 - "The VALUE clause shall not be specified
      *> for data items of class index, object, or pointer." IX is
      *> USAGE INDEX with a VALUE in a record after a CD. Accepting it
      *> fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP05.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 B1 PIC X(4).
           05 IX USAGE INDEX VALUE 1.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-dde-cd-value-on-pointer
      *> rules: [2002-SR-13.14.2-10]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR10 - "The VALUE clause shall not be specified
      *> for data items of class index, object, or pointer." PX is
      *> USAGE POINTER with VALUE 0, the first record after an output
      *> CD (level 1, as §2002:13.16.58.2 SR13 asks of a pointer; the
      *> first record, where §2002:A.1.2.2 SR9 admits VALUE). The
      *> literal 0 keeps the entry inside Format 1 of §2002:13.16.61.1
      *> (NULL is a predefined address, not a literal). Accepting it
      *> fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP06.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  PX USAGE POINTER VALUE 0.
       01  CDREC PIC X(4).
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-dde-cd-bwz-group
      *> rules: [2002-SR-13.14.2-11]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR11 - "The SYNCHRONIZED, PICTURE, JUSTIFIED,
      *> and BLANK WHEN ZERO clauses may be specified only for an
      *> elementary data item." G1 is a group written with BLANK WHEN
      *> ZERO in a record after a CD. Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP12.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 G1 BLANK WHEN ZERO.
              10 B1 PIC 9(4).
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-dde-cd-elementary-only-clauses
      *> rules: [2002-SR-13.14.2-11]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR11 - "The SYNCHRONIZED, PICTURE, JUSTIFIED,
      *> and BLANK WHEN ZERO clauses may be specified only for an
      *> elementary data item." All four on elementary items of a
      *> record after a CD; refusing any fails the case. B1 JUSTIFIED
      *> RIGHT receives "AB": right-aligned, space fill on the left
      *> (§2002:13.16.30.3 GR2), [ AB]. B2 BLANK WHEN ZERO receives
      *> zero: all spaces (§2002:13.16.8.3 GR1), then 5: 005. B3
      *> SYNCHRONIZED holds 7, moved to a PIC 9(4) item: 0007.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP07.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W4 PIC 9(4).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 G1.
              10 B1 PIC X(4) JUSTIFIED RIGHT.
              10 B2 PIC 9(3) BLANK WHEN ZERO.
              10 B3 PIC S9(4) COMP SYNCHRONIZED.
       PROCEDURE DIVISION.
           MOVE "AB" TO B1
           MOVE 0 TO B2
           DISPLAY "B1=[" B1 "] B2=[" B2 "]"
           MOVE 5 TO B2
           MOVE 7 TO B3
           MOVE B3 TO W4
           DISPLAY "B2=[" B2 "] B3=" W4
           GOBACK.
       END PROGRAM G2DDP07.
      *>--- test
      *> id: g2-dde-cd-justified-group
      *> rules: [2002-SR-13.14.2-11]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR11 - "The SYNCHRONIZED, PICTURE, JUSTIFIED,
      *> and BLANK WHEN ZERO clauses may be specified only for an
      *> elementary data item." G1 is a group written with JUSTIFIED in
      *> a record after a CD. Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP11.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 G1 JUSTIFIED RIGHT.
              10 B1 PIC X(4).
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-dde-cd-picture-group
      *> rules: [2002-SR-13.14.2-11]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR11 - "The SYNCHRONIZED, PICTURE, JUSTIFIED,
      *> and BLANK WHEN ZERO clauses may be specified only for an
      *> elementary data item." G1 is a group written with PICTURE in a
      *> record after a CD. Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP10.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 G1 PIC X(4).
              10 B1 PIC X(4).
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-dde-cd-sync-group
      *> rules: [2002-SR-13.14.2-11]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR11 - "The SYNCHRONIZED, PICTURE, JUSTIFIED,
      *> and BLANK WHEN ZERO clauses may be specified only for an
      *> elementary data item." G1 is a group written with SYNCHRONIZED
      *> in a record after a CD. Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP09.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 G1 SYNCHRONIZED.
              10 B1 PIC X(4).
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-dde-ws-sync-group
      *> rules: [2002-SR-13.14.2-11]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR11 - "The SYNCHRONIZED, PICTURE, JUSTIFIED,
      *> and BLANK WHEN ZERO clauses may be specified only for an
      *> elementary data item." G1 is a group with SYNCHRONIZED in
      *> working-storage (2002 names SYNCHRONIZED here; later editions
      *> do not). Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP08.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WREC.
           05 G1 SYNCHRONIZED.
              10 B1 PIC X(4).
       PROCEDURE DIVISION.
           STOP RUN.
