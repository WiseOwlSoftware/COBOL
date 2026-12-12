      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-dde-cd-88-pointer
      *> rules: [2002-SR-13.14.2-22]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR22 - a condition-name shall not be associated
      *> with e) "A data item of the class index, object, or pointer":
      *> PX is USAGE POINTER, the first record after an output CD
      *> (level 1, as §2002:13.16.58.2 SR13 asks of a pointer; the
      *> first record, where §2002:A.1.2.2 SR9 admits VALUE). Accepting
      *> it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP21.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  PX USAGE POINTER.
           88 PX-N VALUE "A".
       01  CDREC PIC X(4).
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-dde-cd-88-sync-group
      *> rules: [2002-SR-13.14.2-22]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR22 - a condition-name shall not be associated
      *> with d) "A group containing items described with a JUSTIFIED
      *> or SYNCHRONIZED clause": G1 holds B1 SYNCHRONIZED. The entry
      *> is in a record after a CD. Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP19.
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
              10 B1 PIC X(2) SYNCHRONIZED.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-dde-cd-condition-name-associations
      *> rules: [2002-SR-13.14.2-22]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR22 - "A condition-name may be associated with
      *> any data description entry that contains a level-number
      *> except" a)-g). In a record after a CD, condition-names follow:
      *> an alphanumeric group of display items (G1, not c), its member
      *> A1, an elementary COMP item (C1: c names groups only), and a
      *> JUSTIFIED and a SYNCHRONIZED elementary item (J1, S1: d names
      *> groups only). Refusing any fails the case. Each condition is
      *> true only when its variable holds the value (§2002:8.8.4.1.4.2
      *> GR3); C1 is tested at 7 and 8.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP17.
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
              88 G1-AB12 VALUE "AB12".
              10 A1 PIC XX.
                 88 A1-AB VALUE "AB".
              10 N1 PIC 99.
           05 C1 PIC 9(4) COMP.
              88 C1-SEVEN VALUE 7.
           05 G3.
              10 J1 PIC X(3) JUSTIFIED RIGHT.
                 88 J1-X VALUE "  X".
              10 S1 PIC S9(4) COMP SYNCHRONIZED.
                 88 S1-ONE VALUE 1.
       PROCEDURE DIVISION.
           MOVE "AB" TO A1
           MOVE 12 TO N1
           IF G1-AB12 DISPLAY "G1-AB12 Y" ELSE DISPLAY "G1-AB12 N"
           END-IF
           IF A1-AB DISPLAY "A1-AB Y" ELSE DISPLAY "A1-AB N" END-IF
           MOVE 7 TO C1
           IF C1-SEVEN DISPLAY "C1-SEVEN Y" ELSE DISPLAY "C1-SEVEN N"
           END-IF
           MOVE 8 TO C1
           IF C1-SEVEN DISPLAY "C1-SEVEN Y" ELSE DISPLAY "C1-SEVEN N"
           END-IF
           MOVE "X" TO J1
           IF J1-X DISPLAY "J1-X Y" ELSE DISPLAY "J1-X N" END-IF
           MOVE 1 TO S1
           IF S1-ONE DISPLAY "S1-ONE Y" ELSE DISPLAY "S1-ONE N" END-IF
           GOBACK.
       END PROGRAM G2DDP17.
      *>--- test
      *> id: g2-dde-redefines-based
      *> rules: [2002-SR-13.14.2-3]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR3 - "The REDEFINES clause shall not be
      *> specified in the same data description entry as the TYPEDEF or
      *> BASED clause."
      *> Leg: the BASED leg, a working-storage level 1 entry B written
      *> REDEFINES A BASED. The TYPEDEF leg is
      *> g2-dde-redefines-typedef. Accepting the entry fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(4) VALUE "ABCD".
       01  B REDEFINES A BASED PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY A
           STOP RUN.
      *>--- test
      *> id: g2-dde-redefines-typedef
      *> rules: [2002-SR-13.14.2-3]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR3 - "The REDEFINES clause shall not be
      *> specified in the same data description entry as the TYPEDEF or
      *> BASED clause."
      *> Leg: the TYPEDEF leg, a working-storage level 1 entry B written
      *> REDEFINES A IS TYPEDEF. The BASED leg is
      *> g2-dde-redefines-based. Accepting the entry fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE13.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(4) VALUE "ABCD".
       01  B REDEFINES A IS TYPEDEF PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY A
           STOP RUN.
      *>--- test
      *> id: g2-dde-cd-entry-order
      *> rules: [2002-SR-13.14.2-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR4 - "If the entry-name clause is specified,
      *> either the data-name format or the filler format may be
      *> specified and the entry-name clause shall immediately follow
      *> the level-number. If no entry-name clause is specified, it is
      *> as though the filler format of the entry-name clause were
      *> specified. The REDEFINES clause, if specified, shall immediately
      *> follow the entry-name clause, if specified; otherwise, the
      *> REDEFINES clause shall immediately follow the level-number. If
      *> the TYPEDEF clause is specified, the data-name format of the
      *> entry-name clause shall also be specified and theTYPEDEF clause
      *> shall immediately follow the entry-name clause.The remaining
      *> clauses may be written in any order."
      *> The granted forms, in a record after a CD (the communication
      *> facility, obsolete at 2002, draws warning COBOL0903) and for the
      *> type declaration in working storage:
      *>   B REDEFINES A PIC X(2)    REDEFINES right after the name
      *>   REDEFINES A PIC X(2)      no name: REDEFINES after the level
      *>   PIC X(2) VALUE "CD"       no name: an implied FILLER
      *>   FILLER VALUE "EF" PIC ..  filler format; VALUE before PICTURE
      *>   D VALUE "GH" PIC X(2) USAGE DISPLAY   the remaining clauses
      *>                             in an order other than the usual
      *>   T3 IS TYPEDEF PIC X(3)    TYPEDEF right after the name
      *> (§2002:13.16.42.2 SR10 keeps VALUE off the redefining entries;
      *> SR4 of that clause keeps REDEFINES off level 1 in this section.)
      *> DERIVATION.
      *>   CDREC is A(2) "AB" (B and the unnamed entry redefine it and
      *>   add no storage), the implied FILLER "CD", the FILLER "EF", D
      *>   "GH", then CT of type T3 = PIC X(3); MOVE "XYZW" TO CT stores
      *>   "XYZ" (alphanumeric MOVE, truncated on the right).
      *>   B shares A's storage (§2002:13.16.42.3 GR2): "B=[AB]".
      *>   "REC=[ABCDEFGHXYZ]" (2+2+2+2+3 = 11 characters).
      *>   D was written VALUE before PIC: "D=[GH]".
      *> A leg fails if any of these entries is refused, if an unnamed
      *> entry is given storage other than a FILLER's, if a redefining
      *> entry adds storage (REC would be longer), or if T3 is not X(3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE15.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T3 IS TYPEDEF PIC X(3).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 A PIC X(2) VALUE "AB".
           05 B REDEFINES A PIC X(2).
           05 REDEFINES A PIC X(2).
           05 PIC X(2) VALUE "CD".
           05 FILLER VALUE "EF" PIC X(2).
           05 D VALUE "GH" PIC X(2) USAGE DISPLAY.
           05 CT TYPE T3.
       PROCEDURE DIVISION.
           MOVE "XYZW" TO CT
           DISPLAY "B=[" B "]"
           DISPLAY "REC=[" CDREC "]"
           DISPLAY "D=[" D "]"
           GOBACK.
       END PROGRAM G2DDE15.
      *>--- test
      *> id: g2-dde-cd-redefines-late
      *> rules: [2002-SR-13.14.2-4]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR4 - "The REDEFINES clause, if specified, shall
      *> immediately follow the entry-name clause, if specified".
      *> Leg: in a record after a CD, B is written PIC X(2) REDEFINES A,
      *> the PICTURE clause between the entry-name and REDEFINES.
      *> The accepted orders are g2-dde-cd-entry-order.
      *> Accepting the entry fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE16.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 A PIC X(2) VALUE "AB".
           05 B PIC X(2) REDEFINES A.
           05 C PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
           DISPLAY CDREC
           STOP RUN.
      *>--- test
      *> id: g2-dde-typedef-late
      *> rules: [2002-SR-13.14.2-4]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR4 - "If the TYPEDEF clause is specified, the
      *> data-name format of the entry-name clause shall also be
      *> specified and theTYPEDEF clause shall immediately follow the
      *> entry-name clause."
      *> Leg: a level 1 type declaration T written PIC X(4) IS TYPEDEF,
      *> the PICTURE clause between the entry-name and TYPEDEF.
      *> Accepting the entry fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE17.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T PIC X(4) IS TYPEDEF.
       01  V TYPE T.
       PROCEDURE DIVISION.
           DISPLAY "X"
           STOP RUN.
      *>--- test
      *> id: g2-dde-typedef-unnamed
      *> rules: [2002-SR-13.14.2-4]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR4 - "If the TYPEDEF clause is specified, the
      *> data-name format of the entry-name clause shall also be
      *> specified".
      *> Leg: a level 1 entry written IS TYPEDEF with no entry-name
      *> clause (so, by the same rule, as though FILLER were written).
      *> Accepting the entry fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE18.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IS TYPEDEF PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "X"
           STOP RUN.
      *>--- test
      *> id: g2-dde-cd-global-05
      *> rules: [2002-SR-13.14.2-6]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR6 - "The GLOBAL clause may be specified only in
      *> data description entries whose level-number is 1."
      *> Leg: in a record after a CD, the level 5 entry G is written
      *> IS GLOBAL. (§2002:13.16.25.2 SR1 does not list a communication
      *> section record either.) The granted level 1 form is
      *> g2-dde-global-level-1. Accepting the entry fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE19.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 A PIC X(2) VALUE "AB".
           05 G PIC X(2) IS GLOBAL.
       PROCEDURE DIVISION.
           DISPLAY CDREC
           STOP RUN.
      *>--- test
      *> id: g2-dde-global-level-1
      *> rules: [2002-SR-13.14.2-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR6 - "The GLOBAL clause may be specified only in
      *> data description entries whose level-number is 1."
      *> The granted form: a working-storage level 1 entry R IS GLOBAL
      *> (§2002:13.16.25.2 SR1 b lists working storage), read by name
      *> from a contained program that does not describe it
      *> (§2002:13.16.25.3 GR1: "All data-names subordinate to a global
      *> name are global names"; GR2: a contained program "may
      *> reference that name without describing it again").
      *> The refused forms are g2-dde-ws-global-77 (level 77) and
      *> g2-dde-cd-global-05 (level 5 in a record after a CD).
      *> DERIVATION. R1 holds "CD" from its VALUE; INNER displays it:
      *>   "R1=CD". A leg fails if the level 1 GLOBAL entry is refused or
      *>   if R1 is not visible in INNER (the compile fails).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE21.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R IS GLOBAL.
           05 R1 PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
           CALL "G2DDE21I"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE21I.
       PROCEDURE DIVISION.
           DISPLAY "R1=" R1
           EXIT PROGRAM.
       END PROGRAM G2DDE21I.
       END PROGRAM G2DDE21.
      *>--- test
      *> id: g2-dde-ws-global-77
      *> rules: [2002-SR-13.14.2-6]
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR6 - "The GLOBAL clause may be specified only in
      *> data description entries whose level-number is 1."
      *> Leg: a working-storage level 77 entry written IS GLOBAL.
      *> Accepting the entry fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE20.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  G PIC X(2) IS GLOBAL.
       PROCEDURE DIVISION.
           DISPLAY "X"
           STOP RUN.
