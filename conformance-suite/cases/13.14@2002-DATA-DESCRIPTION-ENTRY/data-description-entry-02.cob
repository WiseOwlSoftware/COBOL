      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-dde-cd-same-as-justified
      *> rules: [2002-SR-13.14.2-12]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR12 - "The SAME AS clause shall not be
      *> specified in the same data description entry with any clauses
      *> except entry-name, EXTERNAL, GLOBAL, level-number, and
      *> OCCURS." B1 writes SAME AS with JUSTIFIED in a record after a
      *> CD. Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WT PIC X(4).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 B1 SAME AS WT JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-dde-same-as-co-clauses
      *> rules: [2002-SR-13.14.2-12]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR12 - "The SAME AS clause shall not be
      *> specified in the same data description entry with any clauses
      *> except entry-name, EXTERNAL, GLOBAL, level-number, and
      *> OCCURS." Each permitted co-clause is written: GLOBAL and
      *> EXTERNAL on level 1 entries in working-storage, OCCURS on an
      *> entry of a record after a CD, and a bare SAME AS there too.
      *> Refusing any fails the case. Each subject takes WT's
      *> description, PIC X(4) (§2002:13.16.47.3 GR1), so "EF" pads to
      *> "EF ", CDREC is 12 positions, and WG and WX pad likewise.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP13.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WT PIC X(4).
       01  WG IS GLOBAL SAME AS WT.
       01  WX IS EXTERNAL SAME AS WT.
       01  L PIC 99.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 B1 SAME AS WT.
           05 B2 SAME AS WT OCCURS 2.
       PROCEDURE DIVISION.
           MOVE "ABCD" TO B1
           MOVE "EF" TO B2(1)
           MOVE "GHIJ" TO B2(2)
           MOVE FUNCTION LENGTH(CDREC) TO L
           DISPLAY "CDREC=[" CDREC "] LEN=" L
           MOVE "KL" TO WG
           MOVE "MN" TO WX
           DISPLAY "WG=[" WG "] WX=[" WX "]"
           GOBACK.
       END PROGRAM G2DDP13.
      *>--- test
      *> id: g2-dde-cd-type-co-clauses
      *> rules: [2002-SR-13.14.2-13]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR13 - "The TYPE clause shall not be specified
      *> in the same data description entry with any clauses except
      *> BASED, CLASS, DEFAULT, DESTINATION, entry-name, ..., OCCURS,
      *> ..., VALUE, and VARYING." In a record after a CD, B1 writes
      *> TYPE alone, B2 TYPE with OCCURS and B3 TYPE with VALUE.
      *> Refusing any fails the case. Each is PIC X(4)
      *> (§2002:13.16.55.3 GR1); B3's VALUE applies (GR3) and takes
      *> effect in the communication section (§2002:13.16.61.3 GR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP15.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TD IS TYPEDEF PIC X(4).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 B1 TYPE TD.
           05 B2 TYPE TD OCCURS 2.
           05 B3 TYPE TD VALUE "WXYZ".
       PROCEDURE DIVISION.
           DISPLAY "B3=[" B3 "]"
           MOVE "ABCD" TO B1
           MOVE "EF" TO B2(1)
           MOVE "GHIJ" TO B2(2)
           DISPLAY "CDREC=[" CDREC "]"
           GOBACK.
       END PROGRAM G2DDP15.
      *>--- test
      *> id: g2-dde-cd-type-justified
      *> rules: [2002-SR-13.14.2-13]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR13 - "The TYPE clause shall not be specified
      *> in the same data description entry with any clauses except
      *> BASED, CLASS, DEFAULT, DESTINATION" and the rest of its list,
      *> which does not name JUSTIFIED. B1 writes TYPE with JUSTIFIED
      *> in a record after a CD. Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TD IS TYPEDEF PIC X(4).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 B1 TYPE TD JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-dde-cd-typedef-level-5
      *> rules: [2002-SR-13.14.2-14]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR14 - "The TYPEDEF clause may be specified only
      *> in a data description entry whose level-number is 1". Refusal
      *> beside g2-dde-typedef-level-1: a level 5 TYPEDEF in a record
      *> after a CD. Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE09.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CI FOR INPUT
           SYMBOLIC QUEUE IS Q1.
       01  CREC.
           05 T IS TYPEDEF PIC X(3).
           05 F PIC X(84).
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-dde-typedef-level-1
      *> rules: [2002-SR-13.14.2-14]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR14 - "The TYPEDEF clause may be specified only
      *> in a data description entry whose level-number is 1 and for
      *> which the data-name format of the entry-name clause is
      *> specified." The granted form, a level 1 named TYPEDEF, is
      *> written and used by TYPE in working storage and in a record
      *> after a CD. Refusing the type declaration fails the compile;
      *> a wrong type (not PIC X(3)) shows as wrong truncation below.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE08.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T3 IS TYPEDEF PIC X(3).
       01  V1 TYPE T3.
       COMMUNICATION SECTION.
       CD  CI FOR INPUT
           SYMBOLIC QUEUE IS Q1.
       01  CREC.
           05 CT TYPE T3.
           05 F PIC X(84).
       PROCEDURE DIVISION.
           MOVE "ABCDE" TO V1
           MOVE "XYZW" TO CT
           DISPLAY "V1=[" V1 "] CT=[" CT "]"
           GOBACK.
       END PROGRAM G2DDE08.
      *>--- test
      *> id: g2-any-length-value-refused
      *> rules: [2002-SR-13.14.2-16]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR16: "If the ANY LENGTH clause is specified, the
      *> only other clauses permitted are level-number, entry-name,
      *> PICTURE, and USAGE." L1 also specifies VALUE, which COBOL-2002
      *> does not permit (2014 adds it, §2014:13.16.2 SR17; the accepted
      *> twin is pb5708-any-length-value-2014). A prohibiting syntax
      *> rule: the program shall be refused (COBOL5978). Before kb/Work
      *> PB5708 it compiled at 2002 and printed L1=XYZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALVR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WA PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
           CALL "G2ALVR2" USING WA
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALVR2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC X ANY LENGTH VALUE "A".
       PROCEDURE DIVISION USING L1.
           DISPLAY "L1=" L1
           GOBACK.
       END PROGRAM G2ALVR2.
       END PROGRAM G2ALVR.
      *>--- test
      *> id: g2-dde-cd-locale-sign
      *> rules: [2002-SR-13.14.2-17]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR17 - "If the LOCALE phrase of the PICTURE
      *> clause is specified, the SIGN clause shall not be specified."
      *> The item is in a record description entry after a CD, which
      *> format 1 governs (§2002:A.1.1). Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE03.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 L1 PIC +ZZZ9.99 LOCALE SIZE IS 14 SIGN IS LEADING.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-dde-cd-condition-name-qualified
      *> rules: [2002-SR-13.14.2-21]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR21 - "Each condition-name is subordinate to the
      *> data-name with which it is associated." Two condition-names
      *> spelled B1-ONE, one under B1 and one under B2, in a record
      *> after a CD. Being subordinate, each is made unique by naming
      *> its conditional variable as qualifier (§2002:8.4.1.1 SR6).
      *> A condition-name not subordinate to its variable would refuse
      *> the qualified references or resolve one to the wrong variable,
      *> which the B2 NOT line and the SET line (B2 set to 1) show.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE10.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 B1 PIC 9.
              88 B1-ONE VALUE 1.
           05 B2 PIC 9.
              88 B1-ONE VALUE 1.
       PROCEDURE DIVISION.
           MOVE 1 TO B1
           MOVE 0 TO B2
           IF B1-ONE OF B1 DISPLAY "B1 ONE" ELSE DISPLAY "B1 NOT"
           END-IF
           IF B1-ONE IN B2 DISPLAY "B2 ONE" ELSE DISPLAY "B2 NOT"
           END-IF
           IF B1-ONE IN B1 IN CDREC DISPLAY "Q ONE"
           ELSE DISPLAY "Q NOT" END-IF
           SET B1-ONE OF B2 TO TRUE
           DISPLAY "CDREC=[" CDREC "]"
           GOBACK.
       END PROGRAM G2DDE10.
      *>--- test
      *> id: g2-dde-cd-88-index
      *> rules: [2002-SR-13.14.2-22]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR22 - a condition-name shall not be associated
      *> with e) "A data item of the class index, object, or pointer":
      *> IX is USAGE INDEX. The entry is in a record after a CD.
      *> Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP22.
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
           05 IX USAGE INDEX.
              88 IX-1 VALUE 1.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-dde-cd-88-justified-group
      *> rules: [2002-SR-13.14.2-22]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR22 - a condition-name shall not be associated
      *> with d) "A group containing items described with a JUSTIFIED
      *> or SYNCHRONIZED clause": G1 holds B1 JUSTIFIED RIGHT. The
      *> entry is in a record after a CD. Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP18.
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
              88 G1-X VALUE "ABCD".
              10 B1 PIC X(4) JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-dde-cd-88-mixed-usage-group
      *> rules: [2002-SR-13.14.2-22]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR22 - a condition-name shall not be associated
      *> with c) "An alphanumeric group containing items with a usage
      *> other than display": G1 holds B2 COMP. The entry is in a
      *> record after a CD. Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP20.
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
              88 G1-X VALUE "AB".
              10 B1 PIC X.
              10 B2 PIC 9 COMP.
       PROCEDURE DIVISION.
           STOP RUN.
