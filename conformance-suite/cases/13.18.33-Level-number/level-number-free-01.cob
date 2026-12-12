*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1246-level-number-three-digits
*> rules: [FMT-13.18.33.2]
*> portable: unverified
*>---
      *> kb/Work PB1246 - ISO 8.3.2.2.13 (cite.py OK): "A level-number, expressed as a one-digit or two-digit number"; 13.18.33.3 SR3 (cite.py OK): "A level-number in the
      *> range of 1 through 9 may be specified as 01 through 09."  `001` is neither, although its value is 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13PPB1246THREEDIGITS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       001  A PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY A.
           STOP RUN.
*>--- test
*> id: pb1246-fd-first-entry-not-level-1
*> rules: [GR-13.18.33.4-1]
*> portable: unverified
*>---
      *> kb/Work PB1246 - ISO 13.11.1 / 13.18.33.4 GR1 (cite.py OK on both): the first entry of a record description shall have level-number 1.
      *> The FD arm: the record area's first entry is level 05.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13PPB1246FDFIRSTNOTONE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "W13PPB1246FDFIRSTNOTONE.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       05  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
*>--- test
*> id: pb2516-constant-ends-record
*> rules: [GR-13.18.33.4-1]
*> portable: unverified
*>---
      *> kb/Work PB2516 - a constant entry ENDS the record description before it. ISO 13.5.2 (cite.py OK) lists
      *> constant-entry and record-description-entry as separate alternatives of the section's entries, and ISO 13.11.1
      *> (cite.py OK): "A record description entry consists of a set of data description entries, the first of which
      *> shall have level-number 1". So K ends D, and 05 B begins a record description that does not start at level 1.
      *> Before the fix B joined D's storage: LENGTH OF D was 2 and DISPLAY D printed AB. (85 has no constant entry.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W37BPB2516CONSTEND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D.
           05  A PIC X VALUE "A".
       01  K CONSTANT AS 3.
           05  B PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY D.
           STOP RUN.
*>--- test
*> id: pb2516_constant_between_records
*> rules: [GR-13.18.33.4-1, SR-13.18.45.3-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB2516 - constant entries BETWEEN records are legal and end the record before them without
      *> touching it. ISO 13.5.2 (cite.py OK): the working-storage section is a repeated choice of 77-level entry,
      *> constant-entry, record-description-entry and type-declaration-entry. ISO 13.18.45.3 SR2 (cite.py OK): the
      *> RENAMES entry R immediately follows D's last entry, so it belongs to D. ISO 13.11.1 (cite.py OK): E begins at
      *> level 1. Expected, from the rules: LENGTH OF D is 2 (A and B only), R is "AB", E is "CCC" and its 88 is true,
      *> S takes K's value 3 and K2 is 4. A walk that leaves D open across K would still print these values, so the
      *> negatives pb2516-constant-ends-record and pb2516-renames-after-constant pin the boundary itself.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W37BPB2516CONSTOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D.
           05  A PIC X VALUE "A".
           05  B PIC X VALUE "B".
       66  R RENAMES A THRU B.
       01  K CONSTANT AS 3.
       01  E.
           05  C PIC X(3) VALUE "CCC".
               88  C-SET VALUE "CCC".
       01  K2 CONSTANT AS 4.
       77  S PIC 9 VALUE K.
       77  L PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LENGTH(D) TO L.
           DISPLAY L " " R " " E " " S " " K2.
           IF C-SET DISPLAY "SET" END-IF.
           GOBACK.
END PROGRAM W37BPB2516CONSTOK.
*>--- test
*> id: pb485-level-77-renames
*> rules: [GR-13.18.33.4-2]
*> portable: unverified
*>---
      *> ISO 13.18.33.4 GR2a: "Level-number 77 is assigned to identify
      *> noncontiguous working storage data items, noncontiguous local
      *> storage data items, and noncontiguous linkage data items, and may
      *> be used only as described by the data description format of the
      *> data description entry." A RENAMES body is 13.16.2 format 2, not
      *> the data description format, so 77 may not head it -- and GR2b
      *> says the same thing from the other side, since format 2 is
      *> written "66 data-name-1 RENAMES ...".
      *> The 77 spelling is the third arm of GR2 and gets its own witness
      *> because 77 is the one special level whose SECTION set (SR5)
      *> admits it in working-storage: nothing but the FORMAT axis rejects
      *> this program. kb/Work PB485.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB485ND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X(2) VALUE "AB".
           05  B PIC X(2) VALUE "CD".
       77  R RENAMES A THRU B.
       PROCEDURE DIVISION.
           DISPLAY G
           STOP RUN.
*>--- test
*> id: pb485-renames-not-level-66
*> rules: [GR-13.18.33.4-2]
*> portable: unverified
*>---
      *> ISO 13.16.2 format 2 is written "66 data-name-1 RENAMES ...",
      *> and 13.18.33.4 GR2b assigns level-number 66 to identify RENAMES
      *> entries. A RENAMES body under any other level-number is neither
      *> format 2 nor format 1.
      *> This is the case that reached the EMITTER: before the screen it
      *> bound as an ordinary subordinate item and generated uncompilable
      *> C# ("_T_0 does not contain a definition for 'R'", CS1061) -- a
      *> backend crash rather than any diagnostic, which is the same shape
      *> the level-78 hole took before PB201 unmasked it. kb/Work PB485.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB485NA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X(2) VALUE "AB".
           05  B PIC X(2) VALUE "CD".
       05  R RENAMES A THRU B.
       PROCEDURE DIVISION.
           DISPLAY R
           STOP RUN.
*>--- test
*> id: pb836_implicit_record_redefinition
*> rules: [GR-13.18.33.4-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB836 - an FD's multiple level-1 entries are IMPLICIT redefinitions of one area, not REDEFINES
      *> clauses.
      *>
      *> THE RULE. ISO 13.18.33.4 GR3: "Multiple level 1 entries subordinate to a FD or SD entry represent
      *> implicit redefinitions of the same area." The REDEFINES-clause syntax rules (13.18.44.3) are about a
      *> written clause and its data-name-2; they do not reach this source, which writes none. A WEAK type
      *> (TYPEDEF without STRONG) may be implicitly redefined - 13.18.57.3 SR4 bars only a STRONG one, and the
      *> negative twin conformance-suite/cases/13.18.57-TYPE/pb836-strong-record-implicitly-redefined pins that side.
      *>
      *> EXPECTED VALUES, DERIVED. The three records share ONE area, left-aligned (13.18.33.4 GR3):
      *>   MOVE "AB12CD" TO R-TEXT sets the six leading positions;
      *>   R-TYPED (TYPE WT: 05 WA PIC X(2), 05 WN PIC 9(2)) then reads WA="AB", WN=12;
      *>   R-NUM (05 NA PIC X(2), 05 NB PIC 9(2), 05 NC PIC X(2)) reads NB+1 = 13 and NC="CD".
      *> COBOL-2002: TYPEDEF / TYPE are 2002 introductions (their own COBOL0900 gate covers 85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB836IMPL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb836impl.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R-TEXT PIC X(6).
       01 R-TYPED TYPE WT.
       01 R-NUM.
          05 NA PIC X(2).
          05 NB PIC 9(2).
          05 NC PIC X(2).
       WORKING-STORAGE SECTION.
       01 WT IS TYPEDEF.
          05 WA PIC X(2).
          05 WN PIC 9(2).
       01 SUM-N PIC 9(2).
       PROCEDURE DIVISION.
           MOVE "AB12CD" TO R-TEXT
           DISPLAY "WA=" WA OF R-TYPED " WN=" WN OF R-TYPED
           COMPUTE SUM-N = NB + 1
           DISPLAY "NB+1=" SUM-N " NC=" NC
           GOBACK.
END PROGRAM PB836IMPL.
*>--- test
*> id: pb981_fd_pointer_record
*> rules: [GR-13.18.33.4-3, DOC-A.1-216]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB981, PB4838 - determination D-FRA (docs/CONFORMANCE.md section 3): a level-1 POINTER record is
      *> legal in the file section (ISO 13.18.60.3 SR14 - "only for an elementary data item at level 1")
      *> and ISO 13.18.33.4 GR3 makes it an implicit redefinition of the FD's area. Its storage is the area's
      *> first 8 positions, the pointer's token of DOC-A.1-216 (the owner decided on 2026-11-06 that a file carries a
      *> pointer leaf as its token and that READ decodes it back), so it is an OUT-OF-LINE record: a WRITE of it sends the
      *> token (fitted to the fixed record size) and a READ makes the record available in it by decoding the
      *> first 8 positions of the record.
      *>   record 1 "0123456789" : R2 = 0123456789; RP decodes "01234567", which this run unit never produced as an
      *>                           address, so RP is no longer P2 (and is not NULL)
      *>   record 2 : RP's token fitted to the fixed record size - RP decodes to the address it was written with (P2),
      *>              and R2 ends in the two fit spaces
      *> This used to be refused (COBOL1697, a REDEFINES rule the source never invoked, then COBOL0899).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB981PTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb981ptr.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R2 PIC X(10).
       01 RP USAGE POINTER.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "WXYZ".
       01 P2 USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           SET RP TO ADDRESS OF X
           SET P2 TO ADDRESS OF X
           OPEN OUTPUT F
           MOVE "0123456789" TO R2
           WRITE R2
           SET RP TO P2
           WRITE RP
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY "R2=[" R2 "]"
           IF RP = P2
               DISPLAY "RP SAME"
           ELSE
               DISPLAY "RP CHANGED"
           END-IF
           IF RP = NULL
               DISPLAY "RP NULL"
           ELSE
               DISPLAY "RP NOT NULL"
           END-IF
           READ F
           DISPLAY "R2 TAIL=[" R2(9:2) "]"
           IF RP = P2
               DISPLAY "RP SAME"
           ELSE
               DISPLAY "RP CHANGED"
           END-IF
           CLOSE F
           GOBACK.
END PROGRAM PB981PTR.
*>--- test
*> id: pb981_fd_variable_length_records
*> rules: [GR-13.18.33.4-3, GR-13.18.43.4-5, GR-13.18.43.4-13]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB981 - determination D-FRA (docs/CONFORMANCE.md section 3): an FD/SD record that is a
      *> dynamic-length item or a variable-length group is an OUT-OF-LINE record. ISO 13.18.33.4 GR3 makes
      *> the FD's level-1 entries implicit redefinitions of one area; ISO 8.5.1.10.3 lets a dynamic-length
      *> item be "located elsewhere", so it shares the area at the transfer boundary: a READ makes the
      *> CURRENT RECORD available in it, and a WRITE sends its contiguous image (ISO 8.5.1.11.2).
      *> The file implies a format 2 RECORD clause (ISO 13.18.43.4 GR5 - implementor-defined).
      *> Record R = A X(3) + D dynamic (LIMIT 20) + B X(2): the fixed run is 5 characters; a record read
      *> back gives D every character beyond the fixed run, up to its maximum (the D-FRA split rule).
      *>   record 1 "ABCHELLOXY"    : A=ABC D=HELLO(5) B=XY ; R2 (the character area) = ABCH ; R3 = all 10
      *>   record 2 "SHOR"          : shorter than the fixed run - A=SHO D=""(0) B="R " ; R3 = SHOR (4)
      *>   record 3 "A LONGER LINE" : 13 - 5 = 8 characters to D - A="A L" D="ONGER LI"(8) B=NE ; R3 13
      *> This used to be refused (COBOL1697/1698, then COBOL0899), and a single-record FD with a
      *> dynamic-length member aborted the run unit at WRITE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB981VL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb981vl.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT G ASSIGN TO "pb981vlg.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT H ASSIGN TO "pb981vlh.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT K ASSIGN TO "pb981vlk.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT S ASSIGN TO "pb981vls.tmp".
       I-O-CONTROL.
           SAME RECORD AREA FOR H K.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 A PIC X(3).
          05 D PIC X DYNAMIC LENGTH LIMIT 20.
          05 B PIC X(2).
       01 R2 PIC X(4).
       01 R3 PIC X DYNAMIC LENGTH.
       FD G.
       01 GR.
          05 GA PIC 9(2).
          05 GD PIC X DYNAMIC LENGTH.
       FD H.
       01 HR PIC X(6).
       FD K.
       01 KR PIC X DYNAMIC LENGTH.
       SD S.
       01 SR.
          05 SK PIC X(2).
          05 SV PIC X DYNAMIC LENGTH LIMIT 10.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "ABC" TO A
           MOVE "HELLO" TO D
           MOVE "XY" TO B
           WRITE R
           MOVE "SHOR" TO R2
           WRITE R2
           MOVE "A LONGER LINE" TO R3
           WRITE R3
           CLOSE F
           OPEN INPUT F
           PERFORM 3 TIMES
             READ F
             DISPLAY "A=[" A "] D=[" D "] LD=" FUNCTION LENGTH(D)
                 " B=[" B "] R2=[" R2 "] R3=[" R3 "] LR3="
                 FUNCTION LENGTH(R3)
           END-PERFORM
           CLOSE F
      *> the implied format 2 frames each record at its written length (ISO 13.18.43.4 GR13 c)
           OPEN OUTPUT G
           MOVE 42 TO GA
           MOVE "VARIABLE" TO GD
           WRITE GR
           MOVE 7 TO GA
           MOVE "" TO GD
           WRITE GR
           CLOSE G
           OPEN INPUT G
           PERFORM 2 TIMES
             READ G
             DISPLAY "GA=" GA " GD=[" GD "] L=" FUNCTION LENGTH(GD)
           END-PERFORM
           CLOSE G
      *> SAME RECORD AREA (ISO 12.4.6.4.4 GR2): a READ of H makes the record available in K's KR too
           OPEN OUTPUT H
           MOVE "SHARED" TO HR
           WRITE HR
           CLOSE H
           OPEN INPUT H
           READ H
           DISPLAY "KR=[" KR "] L=" FUNCTION LENGTH(KR)
           CLOSE H
      *> an SD variable-length record: RELEASE sends the contiguous image, RETURN decomposes it
           SORT S ON ASCENDING KEY SK
               INPUT PROCEDURE IS P-IN
               OUTPUT PROCEDURE IS P-OUT
           GOBACK.
       P-IN.
           MOVE "BB" TO SK
           MOVE "SECOND" TO SV
           RELEASE SR
           MOVE "AA" TO SK
           MOVE "FIRST-LONG" TO SV
           RELEASE SR
           MOVE "CC" TO SK
           MOVE "" TO SV
           RELEASE SR.
       P-OUT.
           PERFORM 3 TIMES
             RETURN S AT END DISPLAY "EOF" END-RETURN
             DISPLAY "SK=" SK " SV=[" SV "] L=" FUNCTION LENGTH(SV)
           END-PERFORM.
END PROGRAM PB981VL.
*>--- test
*> id: pb485-level-number-missing
*> rules: [SR-13.18.33.3-1]
*> portable: unverified
*>---
      *> ISO 13.18.33.3 SR1: "A level-number is required as the first
      *> element in each data description or screen description entry."
      *> The remaining arm of the clause, and the one arm that is enforced
      *> STRUCTURALLY rather than by the COBOL1746 screen: every
      *> grammar rule that spells an entry -- dataDescriptionEntry,
      *> linkageProcedureParameter, reportGroupEntry,
      *> screenDescriptionEntry -- opens with a mandatory levelNumber, so
      *> an entry without one cannot parse and the requirement cannot be
      *> evaded. This witness exists because a rule enforced by the
      *> grammar's SHAPE has no code site to point at, and an unwitnessed
      *> structural claim is indistinguishable from an unchecked one.
      *> kb/Work PB485.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB485N7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(4) VALUE "ABCD".
       W PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY V
           STOP RUN.
