      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-renames-ws-two-records
      *> rules: [2002-SR-13.16.43.2-4]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR4 - data-name-2 and data-name-3 "shall be names
      *> of elementary items or groups of elementary items in the same
      *> record". A1 (record A) THRU B1 (record B) in working storage is
      *> refused.
      *> cite.py --check of the quoted rule: OK. Refused at --std 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RENN5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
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
      *> id: g2-renames-cd-level-01
      *> rules: [2002-SR-13.16.43.2-5]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR5 - "Neither data-name-2 nor data-name-3 shall
      *> refer to an entry that is described with level-number 1, 66, 77, or
      *> 88." R renames the level-01 record A under a CD: refused.
      *> cite.py --check of the quoted rule: OK. Refused at --std 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RENN6.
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
       66  R RENAMES A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: g2-renames-cd-level-66
      *> rules: [2002-SR-13.16.43.2-5]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR5 - "Neither data-name-2 nor data-name-3 shall
      *> refer to an entry that is described with level-number 1, 66, 77, or
      *> 88." R2 renames the level-66 entry R1 under a CD: refused.
      *> cite.py --check of the quoted rule: OK. Refused at --std 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RENN7.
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
       66  R1 RENAMES A1.
       66  R2 RENAMES R1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: g2-renames-cd-level-88
      *> rules: [2002-SR-13.16.43.2-5]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR5 - "Neither data-name-2 nor data-name-3 shall
      *> refer to an entry that is described with level-number 1, 66, 77, or
      *> 88." R renames the level-88 condition-name A1C under a CD: refused.
      *> cite.py --check of the quoted rule: OK. Refused at --std 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RENN8.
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
              88 A1C VALUE "XX".
           05 A2 PIC X(2).
       66  R RENAMES A1C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: g2-renames-qualified-operands
      *> rules: [2002-SR-13.16.43.2-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR6 - "Data-name-2 and data-name-3 may be
      *> qualified." A and B are each declared twice in R1 (under G1 and
      *> G2), so every operand below resolves only through its qualifier:
      *> OF and IN, one and two levels. Expected lines, from §2002:13.16.43.3
      *> GR2 (THRU: an alphanumeric group from data-name-2 through
      *> data-name-3) and GR1 (no THRU: data-name-2's storage and
      *> attributes), with R1 laid out A1 B1 A2 B2:
      *>   X1=A2B2 - A OF G2 THRU B OF G2;
      *>   X2=B1A2 - B OF G1 THRU A IN G2, positions 3 to 6;
      *>   X3=A1   - A OF G1 OF R1.
      *> A leg fails if a qualified operand is refused, or resolves to the
      *> other A or B (each line then reads a different pair).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REN24.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05 G1.
              10 A PIC X(2) VALUE "A1".
              10 B PIC X(2) VALUE "B1".
           05 G2.
              10 A PIC X(2) VALUE "A2".
              10 B PIC X(2) VALUE "B2".
       66  X1 RENAMES A OF G2 THRU B OF G2.
       66  X2 RENAMES B OF G1 THRU A IN G2.
       66  X3 RENAMES A OF G1 OF R1.
       PROCEDURE DIVISION.
           DISPLAY "X1=" X1
           DISPLAY "X2=" X2
           DISPLAY "X3=" X3
           GOBACK.
       END PROGRAM G2REN24.
      *>--- test
      *> id: g2-renames-odo-in-range
      *> rules: [2002-SR-13.16.43.2-7]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR7 - "None of the items within the range,
      *> including data-name-2 and data-name-3, if specified, shall be ...
      *> a variable-occurrence data item", which §2002:4 defines as "A
      *> table element that is repeated a variable number of times". The
      *> range N THRU G includes T, described OCCURS 1 TO 3 DEPENDING ON N.
      *> Neither operand has an OCCURS clause nor is subordinate to one
      *> (G contains T; it is not subordinate to it), so SR3 does not reach
      *> it and only SR7 rejects the 66 entry, at its line. Fails if the
      *> entry is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REN28.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WREC.
           05 N PIC 9.
           05 G.
              10 C PIC X.
              10 T PIC X OCCURS 1 TO 3 DEPENDING ON N.
       66  X1 RENAMES N THRU G.
       PROCEDURE DIVISION.
           DISPLAY C
           STOP RUN.
      *>--- test
      *> id: g2-renames-strong-object
      *> rules: [2002-SR-13.16.43.2-7]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR7 - "None of the items within the range,
      *> including data-name-2 and data-name-3, if specified, shall be of
      *> class object or pointer". At 2002 a USAGE OBJECT REFERENCE item may
      *> be "an elementary data item with level 1 or subordinate to a type
      *> declaration that includes the STRONG phrase" (§2002:13.16.58.2
      *> SR13), and a level-1 item cannot be a RENAMES operand
      *> (§2002:13.16.43.2 SR5), so the only legal place for an object
      *> reference inside a range is a strongly-typed group: OB sits between
      *> S1 and S2 of R2 TYPE ST. The 66 entry is refused at its line (the
      *> object arm and the strong arm of SR7 both apply; no legal 2002
      *> program separates them). The pointer twin is
      *> g2-renames-strong-pointer. Fails if the entry is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REN29.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05 S1 PIC X(8).
           05 OB USAGE OBJECT REFERENCE.
           05 S2 PIC X(8).
       01  R2 TYPE ST.
       66  X1 RENAMES S1 OF R2 THRU S2 OF R2.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
      *>--- test
      *> id: g2-renames-strong-pointer
      *> rules: [2002-SR-13.16.43.2-7]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR7 - "None of the items within the range,
      *> including data-name-2 and data-name-3, if specified, shall be of
      *> class object or pointer". At 2002 a USAGE POINTER item may be
      *> "an elementary data item with level 1 or subordinate to a type
      *> declaration that includes the STRONG phrase" (§2002:13.16.58.2
      *> SR13), and a level-1 item cannot be a RENAMES operand
      *> (§2002:13.16.43.2 SR5), so the only legal place for a pointer
      *> inside a range is a strongly-typed group: P sits between S1 and S2
      *> of R2 TYPE ST. The 66 entry is refused at its line (the pointer arm
      *> and the strong arm of SR7 both apply; no legal 2002 program
      *> separates them). Fails if the entry is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REN27.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05 S1 PIC X(8).
           05 P USAGE POINTER.
           05 S2 PIC X(8).
       01  R2 TYPE ST.
       66  X1 RENAMES S1 OF R2 THRU S2 OF R2.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
      *>--- test
      *> id: g2-renames-strong-record
      *> rules: [2002-SR-13.16.43.2-7]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR7 - "None of the items within the range,
      *> including data-name-2 and data-name-3, if specified, shall be ...
      *> an item subordinate to a strongly-typed group item". R2 is
      *> declared TYPE ST, and ST is a STRONG type declaration, so R2 is a
      *> strongly-typed group item and S1 and S2 are subordinate to it; the
      *> 66 entry is refused at its line. Fails if the entry is accepted.
      *> The program also violates §2002:13.16.55.2 SR3 ("the
      *> subject of the entry shall not be renamed in whole or in
      *> part"), so the refusal does not show that the SR7 strong arm
      *> is checked apart from the TYPE-clause rule; no legal 2002
      *> program separates the two.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REN25.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05 S1 PIC X(4).
           05 S2 PIC X(4).
       01  R2 TYPE ST.
       66  X1 RENAMES S1 OF R2 THRU S2 OF R2.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
      *>--- test
      *> id: g2-renames-strong-subgroup
      *> rules: [2002-SR-13.16.43.2-7]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR7 - "None of the items within the range,
      *> including data-name-2 and data-name-3, if specified, shall be ...
      *> a strongly-typed group item". Data-name-2 SG OF R is itself a
      *> strongly-typed group item (TYPE ST, ST a STRONG type declaration).
      *> SG may sit below level 1 only inside a STRONG type declaration
      *> (§2002:13.16.55.2 SR6), here ST2, so the range is also subordinate
      *> to the strongly-typed record R: at 2002 the two arms always occur
      *> together. The 66 entry is refused at its line. The level-1 record
      *> arm alone is g2-renames-strong-record. Fails if the entry is
      *> accepted.
      *> The program also violates §2002:13.16.55.2 SR3 ("the
      *> subject of the entry shall not be renamed in whole or in
      *> part"), so the refusal does not show that the SR7 strong arm
      *> is checked apart from the TYPE-clause rule; no legal 2002
      *> program separates the two.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REN26.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05 S1 PIC X(4).
           05 S2 PIC X(4).
       01  ST2 TYPEDEF STRONG.
           05 W1 PIC X(2).
           05 SG TYPE ST.
           05 W2 PIC X(2).
       01  R TYPE ST2.
       66  X1 RENAMES SG OF R THRU W2 OF R.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
      *>--- test
      *> id: g2-renames-cd-bit-fraction
      *> rules: [2002-SR-13.16.43.2-9]
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR9 - "The area described by data-name-2 THROUGH
      *> data-name-3 shall define an integral number of bytes." B1 THRU B2
      *> spans two one-bit USAGE BIT items, 2 bits, under a CD: refused.
      *> cite.py --check of the quoted rule: OK. Refused at --std 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RENN9.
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
           05 B1 PIC 1 USAGE BIT.
           05 B2 PIC 1 USAGE BIT.
           05 A2 PIC X(2).
       66  R RENAMES B1 THRU B2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
