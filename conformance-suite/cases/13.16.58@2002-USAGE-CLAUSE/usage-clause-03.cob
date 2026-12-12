      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2002-cd-record-active-class
      *> rules: [2002-SR-13.16.58.2-15]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR15 - "The ACTIVE-CLASS phrase may be
      *> specified only in a factory definition, an instance definition,
      *> or the linkage or local-storage section of a method definition."
      *> The communication section is located in the data division of a
      *> source program (§2002:A.1.1), so a record description entry
      *> under a CD is never in any of those positions: the ACTIVE-CLASS
      *> phrase on COBJ below violates SR15 and the entry is refused.
      *> The permitted positions are written and run at 2002 by
      *> cases/13.18.60-USAGE/pb496_active_class_positions and
      *> cases/9.3.6-Method-invocation/pb389_object_reference_descriptor.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2USG03.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  COBJ USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION.
           SET COBJ TO NULL.
           STOP RUN.
      *>--- test
      *> id: g2002-cd-pointer-to-type-no-typedef
      *> rules: [2002-SR-13.16.58.2-17]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR17 - "If type-name-1 is specified, theTYPEDEF
      *> clause shall be specified for the subject of the entry."
      *> The record description entries after an output CD are ordinary
      *> data description entries that implicitly redefine its record
      *> area (§2002:A.1.2.2 SR9), so the USAGE syntax rules reach them.
      *> CT writes USAGE POINTER TO T without TYPEDEF: refused. (A
      *> TYPEDEF entry cannot stand under a CD at all, so no CD entry may
      *> carry type-name-1.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UR16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF PIC X(4).
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT.
       01  CT USAGE POINTER TO T.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2002-cd-program-pointer-to-no-typedef
      *> rules: [2002-SR-13.16.58.2-18]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR18 - "If program-prototype-name-1 is specified,
      *> theTYPEDEF clause shall be specified for the subject of the entry."
      *> The record description entries after an output CD are ordinary
      *> data description entries that implicitly redefine its record
      *> area (§2002:A.1.2.2 SR9), so the USAGE syntax rules reach them.
      *> CQ writes USAGE PROGRAM-POINTER TO G2URPTC without TYPEDEF:
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2URPTC IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM G2URPTC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UR18.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM G2URPTC.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT.
       01  CQ USAGE PROGRAM-POINTER TO G2URPTC.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM G2UR18.
      *>--- test
      *> id: g2002-program-pointer-to-no-typedef
      *> rules: [2002-SR-13.16.58.2-18]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR18 - "If program-prototype-name-1 is specified,
      *> theTYPEDEF clause shall be specified for the subject of the entry."
      *> PP writes USAGE PROGRAM-POINTER TO G2URPT, a prototype the
      *> repository names, without TYPEDEF: refused (and nothing else is
      *> wrong with the program).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2URPT IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM G2URPT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UR17.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM G2URPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP USAGE PROGRAM-POINTER TO G2URPT.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM G2UR17.
      *>--- test
      *> id: g2-usage-cd-pic-n-display
      *> rules: [2002-SR-13.16.58.2-19]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR19 - "Only the NATIONAL phrase may be
      *> specified in a USAGE clause associated with an elementary data
      *> item whose explicit or implicit picture character-string
      *> contains the symbol 'N'." N1 PIC N(2) USAGE DISPLAY sits in a
      *> record description entry under an output CD (§2002:A.1.1.2), so
      *> the entry is refused (COBOL0881). Fails if the compiler accepts
      *> it in the communication section. The accepted form is
      *> g2-usage-pic-n-national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2USG06.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           TEXT LENGTH IS TL
           STATUS KEY IS SK.
       01  CR.
           05 N1 PIC N(2) USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-usage-pic-n-national
      *> rules: [2002-SR-13.16.58.2-19]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR19 - "Only the NATIONAL phrase may be
      *> specified in a USAGE clause associated with an elementary data
      *> item whose explicit or implicit picture character-string
      *> contains the symbol 'N'." The granted form: N1 (working
      *> storage) is PIC N(2) with an explicit USAGE NATIONAL; N2 is
      *> PIC N(2) with no USAGE clause. Both are accepted and are the
      *> same national item: each equals N"XY" ("EQ") and N1 has N2's
      *> BYTE-LENGTH ("LEN SAME"). Fails if the explicit NATIONAL
      *> phrase is refused, or gives an item of another width or
      *> content. The refused form (USAGE DISPLAY with PIC N, in a CD
      *> record) is g2-usage-cd-pic-n-display.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2USG05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1  PIC N(2) USAGE NATIONAL VALUE N"XY".
       01  N2  PIC N(2) VALUE N"XY".
       01  L1  PIC 99.
       01  L2  PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           IF N1 = N"XY" AND N2 = N"XY"
               DISPLAY "EQ"
           ELSE
               DISPLAY "NE"
           END-IF
           MOVE FUNCTION BYTE-LENGTH(N1) TO L1
           MOVE FUNCTION BYTE-LENGTH(N2) TO L2
           IF L1 = L2
               DISPLAY "LEN SAME"
           ELSE
               DISPLAY "LEN DIFF"
           END-IF
           GOBACK.
       END PROGRAM G2USG05.
      *>--- test
      *> id: g2002-cd-usage-group-contradicts
      *> rules: [2002-SR-13.16.58.2-2]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR2 - "If the USAGE clause is written in the
      *> data description entry for a group item, it may also be written
      *> in the data description entry for any subordinate elementary
      *> item or group item, but the same usage shall be specified in
      *> both entries." At 2002 the record description entries after a
      *> CD entry are ordinary data description entries
      *> (§2002:A.1.1.2): CR is USAGE DISPLAY and its subordinate X
      *> writes USAGE BINARY, so X is refused. The permitted form (the
      *> same usage written in both) runs in g2002-cd-usage-group-same.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UCD05.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  CR USAGE DISPLAY.
           05  X PIC 9(4) USAGE BINARY.
       PROCEDURE DIVISION.
           MOVE 1 TO X.
           STOP RUN.
      *>--- test
      *> id: g2002-cd-usage-group-same
      *> rules: [2002-SR-13.16.58.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> At 2002 the record description entries after a CD entry are
      *> ordinary data description entries (§2002:A.1.1.2), so the
      *> USAGE rules govern the CD record CR as they do working storage.
      *> §2002:13.16.58.2 SR2 - "If the USAGE clause is written in the
      *>   data description entry for a group item, it may also be
      *>   written in the data description entry for any subordinate
      *>   elementary item or group item, but the same usage shall be
      *>   specified in both entries." GB (USAGE BINARY) has the same
      *>   usage written again on the elementary B1, on the subordinate
      *>   group BG and on the elementary B3 of BG; GD (USAGE DISPLAY)
      *>   has it written again on D1. The program is accepted.
      *> §2002:13.16.58.3 GR1 - the group usage applies to each
      *>   elementary item in the group, so B2 (no USAGE written) is
      *>   BINARY as B1 and B3 are: same picture, same usage, same
      *>   length (line BINARY SAME). B3 = -1234 + 5678 = 4444 (line
      *>   SUM= 4444, PIC -9(4) puts a space for the positive sign).
      *>   D1 holds XY and GD is its 2 positions (line D1=XY LEN=02).
      *> It fails if the repeated same usage is refused in a CD record,
      *> or if a written and an inherited usage differ in length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UCD01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-SUM PIC -9(4).
       01  W-LEN PIC 99.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  CR.
           05  GB USAGE BINARY.
               10  B1 PIC S9(4) USAGE BINARY.
               10  B2 PIC S9(4).
               10  BG USAGE BINARY.
                   15  B3 PIC S9(4) USAGE BINARY.
           05  GD USAGE DISPLAY.
               10  D1 PIC X(2) USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN.
           MOVE -1234 TO B1
           MOVE 5678 TO B2
           COMPUTE B3 = B1 + B2
           IF FUNCTION LENGTH(B1) = FUNCTION LENGTH(B2)
              AND FUNCTION LENGTH(B2) = FUNCTION LENGTH(B3)
               DISPLAY "BINARY SAME"
           ELSE
               DISPLAY "BINARY DIFFERENT"
           END-IF
           MOVE B3 TO W-SUM
           DISPLAY "SUM=" W-SUM
           MOVE "XY" TO D1
           COMPUTE W-LEN = FUNCTION LENGTH(GD)
           DISPLAY "D1=" D1 " LEN=" W-LEN
           GOBACK.
       END PROGRAM G2UCD01.
      *>--- test
      *> id: g2002-cd-usage-comp-group-alpha
      *> rules: [2002-SR-13.16.58.2-3]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR3 - "... or an elementary data item
      *> subordinate to a group item whose declaration contains, a USAGE
      *> clause specifying BINARY, COMPUTATIONAL, or PACKED-DECIMAL shall
      *> be specified only with a picture character-string that
      *> describes a numeric item." At 2002 the record description
      *> entries after a CD entry are ordinary data description entries
      *> (§2002:A.1.1.2): X is subordinate to the USAGE COMP group CR of
      *> the CD and has PIC X(4), so it is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UCD07.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  CR USAGE COMP.
           05  X PIC X(4).
       PROCEDURE DIVISION.
           MOVE "AB" TO X.
           STOP RUN.
      *>--- test
      *> id: g2002-cd-usage-packed-alpha
      *> rules: [2002-SR-13.16.58.2-3]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR3 - "An elementary data item whose
      *> declaration contains ... a USAGE clause specifying BINARY,
      *> COMPUTATIONAL, or PACKED-DECIMAL shall be specified only with a
      *> picture character-string that describes a numeric item." At
      *> 2002 the record description entries after a CD entry are
      *> ordinary data description entries (§2002:A.1.1.2): X in the CD
      *> record CR is PACKED-DECIMAL with PIC X(4) and is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UCD06.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  CR.
           05  X PIC X(4) USAGE PACKED-DECIMAL.
       PROCEDURE DIVISION.
           MOVE "AB" TO X.
           STOP RUN.
      *>--- test
      *> id: g2002-cd-usage-bit-inherited-pic-9
      *> rules: [2002-SR-13.16.58.2-4]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR4 - "a USAGE clause specifying BIT shall be
      *> specified only with a picture character-string that describes a
      *> boolean data item", written on the item or on a group above it.
      *> The record description entries after an output CD are ordinary
      *> data description entries that implicitly redefine its record
      *> area (§2002:A.1.2.2 SR9), so the USAGE syntax rules reach them.
      *> CB inherits BIT from group CG and has PICTURE 9: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UR03.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT.
       01  CR.
           05 CG USAGE BIT.
              10 CA PIC 1.
              10 CB PIC 9.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2002-cd-usage-bit-written-pic-9
      *> rules: [2002-SR-13.16.58.2-4]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR4 - "a USAGE clause specifying BIT shall be
      *> specified only with a picture character-string that describes a
      *> boolean data item", written on the item or on a group above it.
      *> The record description entries after an output CD are ordinary
      *> data description entries that implicitly redefine its record
      *> area (§2002:A.1.2.2 SR9), so the USAGE syntax rules reach them.
      *> CZ writes USAGE BIT with PICTURE 9, a numeric item: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UR02.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT.
       01  CR.
           05 CY PIC 1 USAGE BIT.
           05 CZ PIC 9 USAGE BIT.
       PROCEDURE DIVISION.
           STOP RUN.
