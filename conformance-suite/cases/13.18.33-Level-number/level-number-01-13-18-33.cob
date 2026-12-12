      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1246_level_hierarchy_legal
      *> rules: [GR-13.18.33.4-1, FMT-13.18.33.2, 1985-FMT-VI.5.7.2, 1985-GR-VI.5.7.4-1, 1985-FMT-XIII.3.14.2, 1985-GR-XIII.3.14.4-1]
      *> accept: [85]
      *>---
      *> kb/Work PB1246 - the positive twin of the pb1246-* negatives.  ISO 13.11.1 (a record description's first entry has level-number 1), 8.5.1.3.2 (a level-77
      *> item stands alone; all items immediately subordinate to a group carry numerically equal level-numbers greater than the group's) and
      *> 13.18.33.3 SR3 (level-numbers 1 through 9 may be written 01 through 09).  Level-numbers need not be consecutive: G's members are 02, B's are 07.
      *>   G = A "AB" + B (B1 "C", B2 "4") + C "E"  -> "ABC4E";   77 W "Z", 77 V "Y", H's one member (level 49) "K".
      *> Expected: [Z][ABC4E][Y][K]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13PPB1246LEGAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  W PIC X VALUE "Z".
       01  G.
           02  A PIC X(2) VALUE "AB".
           02  B.
               07  B1 PIC X VALUE "C".
               07  B2 PIC 9 VALUE 4.
           02  C PIC X VALUE "E".
       77  V PIC X VALUE "Y".
       01  H.
           49  K PIC X VALUE "K".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "[" W "][" G "][" V "][" H "]".
           EXIT PROGRAM.
       END PROGRAM W13PPB1246LEGAL.
      *>--- test
      *> id: pb5729_fd_later_record_redefines
      *> rules: [GR-13.18.33.4-3]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> §2023:13.18.33.4 GR3: the level 1 entries of one FD are "implicit redefinitions of the same
      *> area". A REDEFINES written under
      *> the SECOND or a LATER record names a sibling inside that
      *> record, which the area makes an alias of the first record's
      *> bytes; the clause is legal there (it is level 05, not the
      *> level 01 SR3 bars). WRITE through RA puts "12AB" in the
      *> area, so after READ: RG-1 = 12, RG-1X (redefining RG-1) = 12,
      *> RG-2 = AB; and in RC, CA = CR = 12AB with CB (a group over
      *> the same area) splitting into 12 and AB. A leg fails if the
      *> compiler crashes or refuses a REDEFINES under record 2 or 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5729B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5729B.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  RA PIC X(4).
       01  RG.
           05 RG-1 PIC 99.
           05 RG-1X REDEFINES RG-1 PIC XX.
           05 RG-2 PIC XX.
       01  RC.
           05 CA PIC X(4).
           05 CR REDEFINES CA PIC X(4).
           05 CB REDEFINES CA.
              10 CB-1 PIC X(2).
              10 CB-2 PIC X(2).
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT F.
           MOVE "12AB" TO RA.
           WRITE RA.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "EOF".
           DISPLAY "RG-1=" RG-1 " RG-1X=" RG-1X " RG-2=" RG-2.
           DISPLAY "CA=" CA " CR=" CR " CB=" CB-1 "/" CB-2.
           CLOSE F.
           GOBACK.
       END PROGRAM PB5729B.
      *>--- test
      *> id: pb5761_typed_pointer_record_below_2002
      *> rules: [GR-13.18.33.4-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5761, the edition below the TYPE clause. The FD
      *> record RP is described through a TYPEDEF and a TYPE clause,
      *> and USAGE POINTER, TYPEDEF and TYPE are all COBOL-2002
      *> additions: X3.23-1985 has none of them, so the program is
      *> refused at 85 (the accepted shape at 2002 is
      *> pb5761_typed_pointer_records).
      *> Fails if the 1985 compiler accepts the TYPEDEF or TYPE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5761TB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5761tb.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       01 RP TYPE PTR-T.
       WORKING-STORAGE SECTION.
       01 PTR-T TYPEDEF USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F1
           MOVE "ABCDEFGH" TO R1
           WRITE R1
           CLOSE F1
           STOP RUN.
      *>--- test
      *> id: pb5761_typed_pointer_records
      *> rules: [GR-13.18.33.4-3, GR-12.4.6.4.4-2, GR-13.18.57.4-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5761. §2023:13.18.33.4 GR3: "Multiple level 1
      *> entries subordinate to a FD or SD entry represent implicit
      *> redefinitions of the same area"; §2023:12.4.6.4.4 GR2: the
      *> files of a record-area SAME clause "share a memory area for
      *> processing the current logical record". §2023:13.18.57.4 GR1:
      *> "The effect of the TYPE clause is as though the data
      *> description identified by type-name-1 had been coded in
      *> place", so RP, SRP and R2P are level-1 data-pointer records
      *> exactly as if written USAGE POINTER TO TPT, and PTR-T is not
      *> STRONG, so nothing bars them from a shared area. RP shares
      *> F1's area with R1, SRP shares S1's with SR1, and R2P (F2's
      *> only record) shares F1's through the SAME RECORD AREA clause.
      *> Expected: a record written from R1 and read back is R1's
      *> content (§2023:14.9.30.4 GR13c: "the record is made available
      *> in the record area"); each pointer record then holds what a
      *> SET or ALLOCATE stores in it while F1 is open.
      *> Fails if the compiler refuses a TYPE-declared pointer record
      *> of a shared area (COBOL0899 before kb/Work PB5761, while the
      *> same record written USAGE POINTER compiled).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5761TP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5761tp1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb5761tp2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT S1 ASSIGN TO "pb5761tps.srt".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       01 RP TYPE PTR-T.
       FD F2.
       01 R2P TYPE PTR-T.
       SD S1.
       01 SR1 PIC X(8).
       01 SRP TYPE PTR-T.
       WORKING-STORAGE SECTION.
       01 TPT TYPEDEF STRONG.
          05 F PIC 9(4).
       01 PTR-T TYPEDEF USAGE POINTER TO TPT.
       01 V TYPE TPT BASED.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F1
           MOVE "ABCDEFGH" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY "R1=" R1
           SET RP TO NULL
           IF RP = NULL DISPLAY "RP NULL" ELSE DISPLAY "RP SET" END-IF
           ALLOCATE V RETURNING R2P
           IF R2P = NULL DISPLAY "R2P NULL" ELSE DISPLAY "R2P SET"
           END-IF
           CLOSE F1
           GOBACK.
       END PROGRAM PB5761TP.
      *>--- test
      *> id: pb5761_composed_out_of_line_records
      *> rules: [GR-13.18.33.4-3, GR-13.18.49.4-1, GR-13.18.57.4-1]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> kb/Work PB5761, the composed arms of a shared record area.
      *> §2023:13.18.33.4 GR3: "Multiple level 1 entries subordinate
      *> to a FD or SD entry represent implicit redefinitions of the
      *> same area". RP is written SAME AS WP: "The effect of the SAME
      *> AS clause is as though the data description identified by
      *> data-name-1 had been coded in place" (§2023:13.18.49.4 GR1),
      *> so RP is a level-1 USAGE POINTER record. RV is written TYPE
      *> VT, "as though the data description identified by type-name-1
      *> had been coded in place" (§2023:13.18.57.4 GR1), so RV is a
      *> group holding a dynamic-length item. No rule bars either from
      *> the FD's area.
      *> Expected: a record written from R1 and read back is R1's
      *> content (§2023:14.9.30.4 GR13c: "the record is made available
      *> in the record area"); RP then holds the NULL a SET stores in
      *> it, and VN and VA the values MOVEd to them, VA all three
      *> characters of "XYZ" (a dynamic-length item takes the length
      *> of what is moved to it).
      *> Fails if the compiler refuses RP or RV (COBOL0899 before
      *> kb/Work PB5761, while the same records written in place
      *> compiled).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5761CO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5761co.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       01 RP SAME AS WP.
       01 RV TYPE VT.
       WORKING-STORAGE SECTION.
       01 WP USAGE POINTER.
       01 VT TYPEDEF.
          05 VN PIC 9.
          05 VA PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F1
           MOVE "ABCDEFGH" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY "R1=" R1
           SET RP TO NULL
           IF RP = NULL DISPLAY "RP NULL" ELSE DISPLAY "RP SET" END-IF
           MOVE 3 TO VN OF RV
           MOVE "XYZ" TO VA OF RV
           DISPLAY "VN=" VN OF RV " VA=" VA OF RV
           CLOSE F1
           GOBACK.
       END PROGRAM PB5761CO.
      *>--- test
      *> id: pb485-level-50-linkage
      *> rules: [SR-13.18.33.3-5]
      *> portable: unverified
      *>---
      *> ISO 13.18.33.3 SR5, the ORDINARY out-of-range case: 50 is one
      *> past the 1 through 49 hierarchy range of 13.18.33.1 and is not
      *> one of the special levels 66, 77 or 88. The linkage section is
      *> the third section SR5 names, and it is the section reached by
      *> BOTH linkage grammar arms (dataDescriptionEntry and the
      *> COBOL-2002 linkageProcedureParameter), so the screen must be
      *> keyed on the section rather than on one entry rule.
      *> kb/Work PB485.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB485N2.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-REC PIC X(4).
       50  L-BAD PIC X(3).
       PROCEDURE DIVISION USING L-REC.
           DISPLAY L-REC
           STOP RUN.
      *>--- test
      *> id: pb485-level-number-unparseable
      *> rules: [SR-13.18.33.3-5]
      *> portable: unverified
      *>---
      *> ISO 13.18.33.3 SR5 again, at the far end of the range: a
      *> twelve-digit level-number is a well-formed INTEGERLIT, so the
      *> grammar accepts it and the screen is the only thing that can
      *> refuse it. It used to become a SILENT lvl = 0 in DataBinder's
      *> bare int.TryParse -- the entry compiled and ran clean, exit 0.
      *> A value no int can hold is out of range for every one of the
      *> four arms by definition, so it takes the same diagnostic rather
      *> than a second mechanism. kb/Work PB485.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB485N6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(4) VALUE "ABCD".
       999999999999 BAD PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY V
           STOP RUN.
