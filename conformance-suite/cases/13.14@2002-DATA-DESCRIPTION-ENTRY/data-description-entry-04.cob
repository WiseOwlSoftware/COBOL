      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-dde-fd-external-filler-record
      *> rules: [2002-SR-13.14.2-7]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR7 - "The data-name format of the entry-name
      *> clause shall be specified for any entry containing the GLOBAL
      *> or EXTERNAL clause, or for record descriptions associated with
      *> a file description entry that contains the EXTERNAL or GLOBAL
      *> clause."
      *> Leg: a record description of an FD EXTERNAL
      *> written as FILLER.
      *> Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g2sr7.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 IS EXTERNAL.
       01  FILLER PIC X(10).
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-dde-fd-global-unnamed-record
      *> rules: [2002-SR-13.14.2-7]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR7 - "The data-name format of the entry-name
      *> clause shall be specified for any entry containing the GLOBAL
      *> or EXTERNAL clause, or for record descriptions associated with
      *> a file description entry that contains the EXTERNAL or GLOBAL
      *> clause."
      *> Leg: a record description of an FD GLOBAL
      *> written with no entry-name.
      *> Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g2sr7.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 IS GLOBAL.
       01   PIC X(10).
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-dde-ws-filler-external
      *> rules: [2002-SR-13.14.2-7]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR7 - "The data-name format of the entry-name
      *> clause shall be specified for any entry containing the GLOBAL
      *> or EXTERNAL clause, or for record descriptions associated with
      *> a file description entry that contains the EXTERNAL or GLOBAL
      *> clause."
      *> Leg: a working-storage level 1 entry with EXTERNAL
      *> written as FILLER.
      *> Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FILLER PIC X IS EXTERNAL.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-dde-ws-unnamed-global
      *> rules: [2002-SR-13.14.2-7]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR7 - "The data-name format of the entry-name
      *> clause shall be specified for any entry containing the GLOBAL
      *> or EXTERNAL clause, or for record descriptions associated with
      *> a file description entry that contains the EXTERNAL or GLOBAL
      *> clause."
      *> Leg: a working-storage level 1 entry with GLOBAL
      *> written with no entry-name.
      *> Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE07.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IS GLOBAL PIC X.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-dde-cd-binary-long-picture
      *> rules: [2002-SR-13.14.2-8]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR8 - "The PICTURE clause shall not be specified
      *> for ... an item whose usage is binary-char, binary-short,
      *> binary-long". M is BINARY-LONG with a PICTURE in a record
      *> after a CD. Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP03.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 A PIC X(2).
           05 M PIC S9(9) BINARY-LONG.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-dde-cd-elementary-no-picture
      *> rules: [2002-SR-13.14.2-8]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR8 - "For any other entry describing an
      *> elementary item, a PICTURE clause shall be specified except as
      *> indicated in syntax rule 9." M is elementary, of usage
      *> display, with no VALUE literal (so SR9 does not apply), in a
      *> record after a CD. Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP02.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 A PIC X(2).
           05 M.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-dde-cd-usage-no-picture
      *> rules: [2002-SR-13.14.2-8, 2002-SR-13.14.2-10]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR8 - "The PICTURE clause shall not be specified
      *> for ... an item whose usage is binary-char, binary-short,
      *> binary-long, ..., index, ..., pointer"; every other elementary
      *> entry carries one. §2002:13.14.2 SR10 - "The VALUE clause
      *> shall not be specified for data items of class index, object,
      *> or pointer", so A (alphanumeric) may carry one. A record
      *> description entry after a CD holds A with PICTURE and VALUE,
      *> and M, S, IX with no PICTURE and no VALUE; a second record PX
      *> (level 1, as §2002:13.16.58.2 SR13 asks of a pointer) has
      *> neither. Refusing any entry fails the case. A=[ABCD] pins A's
      *> VALUE taking effect in the communication section
      *> (§2002:13.16.61.3 GR4); M=07 S=12 pins M and S as integer
      *> binary items holding 7 and 12; PX=NULL pins PX as a pointer
      *> set to NULL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W2 PIC 99.
       01  W3 PIC 99.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 A PIC X(4) VALUE "ABCD".
           05 M BINARY-LONG.
           05 S BINARY-SHORT.
           05 IX USAGE INDEX.
       01  PX USAGE POINTER.
       PROCEDURE DIVISION.
           DISPLAY "A=[" A "]"
           MOVE 7 TO M
           MOVE 12 TO S
           MOVE M TO W2
           MOVE S TO W3
           DISPLAY "M=" W2 " S=" W3
           SET PX TO NULL
           IF PX = NULL DISPLAY "PX=NULL"
           ELSE DISPLAY "PX NOT NULL" END-IF
           GOBACK.
       END PROGRAM G2DDP01.
      *>--- test
      *> id: g2-dde-cd-implied-picture
      *> rules: [2002-SR-13.14.2-9]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR9 - "The PICTURE clause may be omitted for an
      *> elementary item when an alphanumeric, boolean, or national
      *> literal is specified in the data-item format of the VALUE
      *> clause", implying PICTURE X(length), 1(length) or N(length).
      *> Four entries in a record after a CD omit PICTURE. Refusing any
      *> fails the case. X and H are alphanumeric: LENGTH counts
      *> alphanumeric positions (§2002:15.39.3 RV3), 5 for "HELLO" and
      *> 3 for X"414243" (three characters). N is national, counted in
      *> national positions (RV2): 2. B is boolean, counted in boolean
      *> positions (RV1): 3. The IF lines pin each VALUE taking effect
      *> (§2002:13.16.61.3 GR4); a wrong implied length or class
      *> changes a LEN or flips a Y to N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L PIC 99.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 X VALUE "HELLO".
           05 H VALUE X"414243".
           05 N VALUE N"HI".
           05 B VALUE B"101".
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(X) TO L
           DISPLAY "X=[" X "] LEN=" L
           MOVE FUNCTION LENGTH(H) TO L
           IF H = X"414243" DISPLAY "H Y LEN=" L
           ELSE DISPLAY "H N LEN=" L END-IF
           MOVE FUNCTION LENGTH(N) TO L
           IF N = N"HI" DISPLAY "N Y LEN=" L
           ELSE DISPLAY "N N LEN=" L END-IF
           MOVE FUNCTION LENGTH(B) TO L
           IF B = B"101" DISPLAY "B Y LEN=" L
           ELSE DISPLAY "B N LEN=" L END-IF
           GOBACK.
       END PROGRAM G2DDP04.
