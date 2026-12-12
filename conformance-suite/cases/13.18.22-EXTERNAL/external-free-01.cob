*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1_cancel_external_unchanged
*> rules: [GR-13.18.22.4-1, GR-14.9.5.4-8]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.5.4 8 — "The contents of data items in external data records described by a program are not
      *> changed when that program is canceled."  DERIVED FROM THE RULE TEXT, and corroborated by a second,
      *> independent clause: §2023:14.6.2.3.3 says "Static and external data are the only data that are in the
      *> last-used state.  External data is always in the last-used state except when the run unit is
      *> activated." — a CANCEL is not a run-unit activation, so external data keeps its contents across one.
      *> THE DISCRIMINATOR.  The same CANCEL that must LEAVE the external record alone must RESET the canceled
      *> program's own working-storage: §2023:13.5.4 GR1 makes "Data items in the working-storage section of a
      *> program that does not have the initial attribute ... static data", and §2023:14.6.2.3.2 3) places static
      *> data in the initial state "The first time the program in which it is described is activated after the
      *> execution of a CANCEL statement referencing the program", where step 2 re-applies the VALUE clause.
      *> So the two storages must PART COMPANY at the CANCEL, and both halves are measured here in one run.
      *> Without the counter half this golden would be vacuous: an implementation that ignored the CANCEL
      *> entirely would also leave the external record untouched and would read as GR8-conforming.
      *> THE SHARING.  §2023:13.18.22.1: "The constituent data items and group data items of an external data record
      *> are available in a run unit to every runtime element that describes the record as external."  The two
      *> descriptions carry the same externalized name and define the same number of bytes, as §2023:13.18.22.4 GR6
      *> requires; that rule does not constrain the SUBORDINATE data-names, so they are deliberately different
      *> here — MAIN writes through L1X-MAIN and the sub reads and writes through L1X-SUB, which is itself the
      *> evidence that one run-unit storage, not two look-alike copies, is in play.
      *> Sequencing note: the sub has returned (GOBACK) before the CANCEL, so §2023:14.9.5.4 5's active-state
      *> prohibition is not engaged and GR3's "in its initial state" applies to the following CALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1XCN01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L1X-SHARED IS EXTERNAL.
          05 L1X-MAIN PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ALPHA" TO L1X-MAIN.
           CALL "L1XCNS".
           DISPLAY "AFTCALL=[" L1X-MAIN "]".
           CANCEL "L1XCNS".
           DISPLAY "AFTCANC=[" L1X-MAIN "]".
           CALL "L1XCNS".
           DISPLAY "AFTRECL=[" L1X-MAIN "]".
           GOBACK.
       END PROGRAM L1XCN01.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1XCNS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L1X-SHARED IS EXTERNAL.
          05 L1X-SUB PIC X(5).
       01 L1X-CTR PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       SUB-P.
           ADD 1 TO L1X-CTR.
           DISPLAY "SUBSEES=[" L1X-SUB "] CTR=" L1X-CTR.
           MOVE "OMEGA" TO L1X-SUB.
           GOBACK.
       END PROGRAM L1XCNS.
*>--- test
*> id: typedef_external
*> rules: [GR-13.18.22.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> EXTERNAL type declaration (ISO 13.18.22 SR1/GR2/GR3 + 13.18.58.3 SR3, COBOL-2023; 2002 and 2014 forbid it, §2002:13.14.2 SR5,
      *> kb/Work PB5710; P10 Step 16 -
      *> the former COBOL1534 stage LIFTED). EXTERNAL on a level-1 TYPEDEF puts the external attribute on
      *> the RECORDS declared with that type (13.18.22 GR3 - the type declaration itself has no storage,
      *> 13.18.58.4 GR2): each level-1 TYPE reference becomes an EXTERNAL record sharing ONE run-unit
      *> ExternalStore cell by its externalized name (GR1/GR5/GR6). MAIN sets the fields, the called program
      *> (its own identical declarations, same run unit) reads them and writes back - both directions prove
      *> the ONE shared storage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPEDEF-EXT-P10TS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CFG-T TYPEDEF IS EXTERNAL.
          05 CFG-NAME PIC X(5).
          05 CFG-NUM  PIC 9(3).
       01 SHARED-CFG TYPE CFG-T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "HELLO" TO CFG-NAME OF SHARED-CFG.
           MOVE 123 TO CFG-NUM OF SHARED-CFG.
           CALL "TYPEDEF-EXT-SUB-P10TS".
           DISPLAY "MAIN=[" CFG-NAME OF SHARED-CFG "]["
               CFG-NUM OF SHARED-CFG "]".
           GOBACK.
       END PROGRAM TYPEDEF-EXT-P10TS.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPEDEF-EXT-SUB-P10TS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CFG-T TYPEDEF IS EXTERNAL.
          05 CFG-NAME PIC X(5).
          05 CFG-NUM  PIC 9(3).
       01 SHARED-CFG TYPE CFG-T.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "SUB=[" CFG-NAME OF SHARED-CFG "]["
               CFG-NUM OF SHARED-CFG "]".
           MOVE 456 TO CFG-NUM OF SHARED-CFG.
           EXIT PROGRAM.
END PROGRAM TYPEDEF-EXT-SUB-P10TS.
*>--- test
*> id: pb1026-external-dynamic-record-at-2002
*> rules: [GR-13.18.22.4-4]
*> portable: unverified
*>---
      *> kb/Work PB1026 - the DYNAMIC LENGTH clause is a COBOL-2014 addition (ISO 8.5.1.10 / 13.18.19), so
      *> below 2014 a dynamic-length record of an EXTERNAL file is refused by the edition gate
      *> (COBOL0900) - the shared out-of-line record area exists only where the clause does.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1026NEG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "pb1026neg.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL.
       01 R1 PIC X(10).
       01 R2 PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT EF
           WRITE R2
           CLOSE EF
           STOP RUN.
*>--- test
*> id: pb1236_external_value_literal_case_is_significant
*> rules: [GR-13.18.22.4-6]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> PB1236 - ISO 13.18.22.4 GR6 via 14.8.4.3: "the VALUE clause
      *>   specification, if any, for each record name" of the source
      *>   elements describing one external data record shall be identical;
      *>   otherwise the CALL is not successful and EC-EXTERNAL-FORMAT-
      *>   CONFLICT is set to exist. A literal's characters are
      *>   significant: "ABCD" and "abcd" are different VALUE
      *>   specifications (only keyword spellings - SPACE / space - are
      *>   case-insensitive).
      *> cite.py --check 13.18.22.4 "Within a run unit, if two or more
      *>   source elements describe the same external data record" -> OK
      *>   13.18.22.4 6)
      *> Derivation: the caller says VALUE "ABCD", PB1236A VALUE "abcd":
      *>   not identical, so the CALL fails and its ON EXCEPTION path sees
      *>   EC-EXTERNAL-FORMAT-CONFLICT: A CONFLICT. The control pair
      *>   (SPACE / space, differing only in the KEYWORD's case) is
      *>   identical and the CALL succeeds: B SUB-RAN.
       >>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1236.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XV PIC X(4) IS EXTERNAL VALUE "ABCD".
       01 XS PIC X(4) IS EXTERNAL VALUE SPACE.
       01 ES PIC X(40).
       PROCEDURE DIVISION.
           CALL "PB1236A"
               ON EXCEPTION MOVE FUNCTION EXCEPTION-STATUS TO ES
               NOT ON EXCEPTION MOVE "SUB-RAN" TO ES
           END-CALL
           IF ES = "EC-EXTERNAL-FORMAT-CONFLICT"
               DISPLAY "A CONFLICT"
           ELSE
               IF ES = "SUB-RAN"
                   DISPLAY "A SUB-RAN"
               ELSE
                   DISPLAY "A OTHER"
               END-IF
           END-IF
           CALL "PB1236B"
               ON EXCEPTION MOVE FUNCTION EXCEPTION-STATUS TO ES
               NOT ON EXCEPTION MOVE "SUB-RAN" TO ES
           END-CALL
           IF ES = "EC-EXTERNAL-FORMAT-CONFLICT"
               DISPLAY "B CONFLICT"
           ELSE
               IF ES = "SUB-RAN"
                   DISPLAY "B SUB-RAN"
               ELSE
                   DISPLAY "B OTHER"
               END-IF
           END-IF
           STOP RUN.
       END PROGRAM PB1236.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1236A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XV PIC X(4) IS EXTERNAL VALUE "abcd".
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PB1236A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1236B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XS PIC X(4) IS EXTERNAL VALUE space.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PB1236B.
*>--- test
*> id: pb5710-typedef-external-weak-below-2023
*> rules: [SR-13.18.22.3-1]
*> portable: unverified
*>---
      *> kb/Work PB5710 - a WEAK EXTERNAL type declaration (TYPEDEF without STRONG) is a COBOL-2023 construct: §2002:13.14.2 SR5 and
      *> §2014:13.16.2 SR5 forbid the EXTERNAL clause in the same data description entry as the TYPEDEF clause, and 2023's
      *> §2023:13.18.22.3 SR1 admits "level 1 type declarations", so below 2023 the edition gate refuses it (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5710W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T IS TYPEDEF IS EXTERNAL PIC X(4).
       01 V TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO V
           DISPLAY V
           STOP RUN.
*>--- test
*> id: pb1236-externalized-name-differs-only-in-case
*> rules: [SR-13.18.22.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1236 - ISO 13.18.22.3 SR2: "In the same source
      *>   element, the externalized name of the subject of the entry that
      *>   includes the EXTERNAL clause shall not be the same as the
      *>   externalized name of any other entry that includes the
      *>   EXTERNAL clause." The run-unit external store keys its cells
      *>   case-insensitively (a data-name's case never matters, 8.3.2),
      *>   so `01 A ... EXTERNAL` and `01 B ... EXTERNAL AS "a"` are ONE
      *>   externalized name: rejected COBOL2159 - they used to alias one
      *>   cell of the first-created width in silence.
      *> cite.py --check 13.18.22.3 "In the same source element, the
      *>   externalized name of the subject of the entry that" -> OK
      *>   13.18.22.3 2)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1236N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) EXTERNAL.
       01 B PIC X(5) EXTERNAL AS "a".
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb511-externalized-name-not-unique
*> rules: [SR-13.18.22.3-2]
*> portable: unverified
*>---
      *> kb/Work PB511 — §2023:13.18.22.3 syntax rule 2: "In the same source element, the externalized name of the
      *> subject of the entry that includes the EXTERNAL clause shall not be the same as the externalized name
      *> of any other entry that includes the EXTERNAL clause."
      *> ⛔ THE RULE ONLY BECAME VIOLABLE WHEN THE AS PHRASE GAINED A GRAMMAR. Before it, every externalized
      *> name was §2023:13.18.22.4 GR5's default — the subject's own data-name or file-name — and §2023:8.4.2.2 already
      *> keeps those unique inside one source element. With literal-1 writable, two subjects can claim ONE
      *> run-unit cell, and the consequence is not a diagnostic-quality one: the cell is keyed by exactly this
      *> name, so a PIC X(3) record and a PIC X(9) record would silently alias one another's storage.
      *> COBOL2159, at every edition that has the phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB511DUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DUP-A IS EXTERNAL AS "PB511DUP" PIC X(3).
       01  DUP-B IS EXTERNAL AS "PB511DUP" PIC X(9).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb511-external-as-figurative
*> rules: [SR-13.18.22.3-3, FMT-13.16.2]
*> portable: unverified
*>---
      *> kb/Work PB511 — §2023:13.18.22.3 syntax rule 3: "Literal-1 shall be an alphanumeric or national literal
      *> and shall be neither a figurative constant nor a zero-length literal." That is the SEVENTH
      *> restatement of the one externalized-name sentence (§2023:11.10.3 SR1, §2023:11.5.3 SR1, §2023:11.6.3 SR1,
      *> §2023:11.7.3 SR1, §2023:12.3.8.3 SR2 and §2023:11.3.3 SR1 are the other six), so it is screened through the ONE
      *> shared ExternalizedName.Screen rather than by a seventh copy of the test — COBOL2156.
      *> Rejected at every edition that HAS the phrase, i.e. 2002 on; at 85 the phrase itself is the
      *> COBOL0900 introduction gate (pb511-external-as-below-2002).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB511FIG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FG IS EXTERNAL AS ZERO PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: message-tag-external
*> rules: [SR-13.18.22.3-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB4740 review R1-2 - 13.18.22.3 SR4: "The EXTERNAL clause shall not be specified for a data item of
      *> class object or pointer." (cite.py --check 13.18.22.3 OK, SR 4.) A message tag is of class message-tag, which
      *> the rule does not list, so USAGE MESSAGE-TAG EXTERNAL is legal source; the screen once refused it with
      *> COBOL1796 because the tag rides the same managed slot as a pointer. Both programs name the same external item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTTAG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG EXTERNAL.
       PROCEDURE DIVISION.
       MAIN.
           SET T TO NULL
           IF T = NULL
              DISPLAY "EXT NULL"
           END-IF
           CALL "EXTTAG2"
           GOBACK.
       END PROGRAM EXTTAG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTTAG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG EXTERNAL.
       PROCEDURE DIVISION.
       MAIN.
           IF T = NULL
              DISPLAY "SHARED NULL"
           END-IF
           GOBACK.
       END PROGRAM EXTTAG2.
*>--- test
*> id: pb1212-external-type-of-class-object
*> rules: [SR-13.18.22.3-4]
*> portable: unverified
*>---
      *> kb/Work PB1212 - ISO 13.18.22.3 SR4 (cite.py OK): the object half of "class object or pointer", acquired through TYPE - the sibling of
      *> pb1212-external-type-of-class-pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13PPB1212EXTTYPEOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OT TYPEDEF USAGE OBJECT REFERENCE.
       01  A TYPE OT EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
*>--- test
*> id: pb1212-external-type-of-class-pointer
*> rules: [SR-13.18.22.3-4]
*> portable: unverified
*>---
      *> kb/Work PB1212 - ISO 13.18.22.3 SR4: "The EXTERNAL clause shall not be specified for a data item of class object or pointer."   cite.py: OK  13.18.22.3 4)  (Syntax rules)
      *> A's description is that of PT (13.18.57.4 GR1), a USAGE POINTER type, so A is a data item of class pointer with the EXTERNAL clause specified.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13PPB1212EXTTYPEPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PT TYPEDEF USAGE POINTER.
       01  A TYPE PT EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
*>--- test
*> id: pb1026_external_out_of_line_records
*> rules: [SR-13.18.22.3-4, GR-13.18.22.4-4]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1026 - an EXTERNAL file whose record area holds OUT-OF-LINE records (determination
      *> D-FRA): a dynamic-length record, a variable-length group record and a pointer-class record.
      *> ISO 13.18.22.4 GR4 b): "the data contained in all record description entries subordinate to that
      *> file description entry is external and may be accessed by any runtime element in the run unit
      *> that describes the same file and records as external" - so ALL of the area is one copy per run
      *> unit, not only its character half. Three separately compiled programs describe the file under
      *> DIFFERENT record names (GR5 externalizes the FILE name), and each sees the others' values.
      *> The WORKING-STORAGE twin (ISO 13.18.22.4 GR1): an EXTERNAL group with a dynamic-length member,
      *> whose member used to be a zero-width window of the shared cell (DISPLAY showed "   ").
      *> Expected values:
      *>   B1: B sees A's stores - WG = "ABC"+"HELLO" (ISO 8.5.1.11.2, contiguous), BR2 = "DYNREC",
      *>       BR3 = "007"+"XY"+"ZZ"; B2: the pointer record A set is not NULL in B.
      *>   A1: A sees B's stores - WG2 "WORLD!", AR2 "B-SIDE", AR3B "LONGER"; A2: B set it to NULL.
      *>   A3: FUNCTION LENGTH(WG) = 3 + 6 = 9 (ISO 15.50.4 - the current length of the dynamic item).
      *>   A4: XC READs the record "0123456789" through its own descriptions; in A, AR1 and AR2 hold it
      *>       whole, and AR3 (fixed run 5) splits it by the D-FRA take step: AR3A "012", AR3B "34567"
      *>       (the 5 characters beyond the fixed run), AR3C "89".
      *>   A5: an ADDRESS-OF-taken variable-length group (the same cell-backed storage shape) keeps its
      *>       dynamic member's VALUE and its fixed members: "PQR"+"ab"+"42", LENGTH 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1026XA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "pb1026x.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL.
       01 AR1 PIC X(10).
       01 AR2 PIC X DYNAMIC LENGTH LIMIT 20.
       01 AR3.
          05 AR3A PIC 9(3).
          05 AR3B PIC X DYNAMIC LENGTH LIMIT 9.
          05 AR3C PIC X(2).
       01 AP USAGE POINTER.
       WORKING-STORAGE SECTION.
       01 WG EXTERNAL.
          05 WG1 PIC X(3).
          05 WG2 PIC X DYNAMIC LENGTH LIMIT 9.
       01 LG.
          05 LG1 PIC X(3).
          05 LG2 PIC X DYNAMIC LENGTH LIMIT 9 VALUE "ab".
          05 LG3 PIC 9(2) VALUE 42.
       01 T PIC X(4).
       01 P USAGE POINTER.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ABC" TO WG1
           MOVE "HELLO" TO WG2
           MOVE "DYNREC" TO AR2
           MOVE 7 TO AR3A
           MOVE "XY" TO AR3B
           MOVE "ZZ" TO AR3C
           SET AP TO ADDRESS OF T
           CALL "PB1026XB"
           DISPLAY "A1 [" WG "] [" AR2 "] [" AR3 "]"
           IF AP = NULL
               DISPLAY "A2 NULL"
           ELSE
               DISPLAY "A2 SET"
           END-IF
           MOVE FUNCTION LENGTH(WG) TO N
           DISPLAY "A3 " N
           OPEN OUTPUT EF
           MOVE "0123456789" TO AR1
           WRITE AR1
           CLOSE EF
           CALL "PB1026XC"
           DISPLAY "A4 [" AR1 "] [" AR2 "] [" AR3A "][" AR3B "]["
               AR3C "]"
           SET P TO ADDRESS OF LG
           MOVE "PQR" TO LG1
           MOVE FUNCTION LENGTH(LG) TO N
           DISPLAY "A5 [" LG "] " N
           GOBACK.
       END PROGRAM PB1026XA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1026XB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "pb1026x.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL.
       01 BR1 PIC X(10).
       01 BR2 PIC X DYNAMIC LENGTH LIMIT 20.
       01 BR3.
          05 BR3A PIC 9(3).
          05 BR3B PIC X DYNAMIC LENGTH LIMIT 9.
          05 BR3C PIC X(2).
       01 BP USAGE POINTER.
       WORKING-STORAGE SECTION.
       01 WG EXTERNAL.
          05 WG1 PIC X(3).
          05 WG2 PIC X DYNAMIC LENGTH LIMIT 9.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "B1 [" WG "] [" BR2 "] [" BR3 "]"
           IF BP = NULL
               DISPLAY "B2 NULL"
           ELSE
               DISPLAY "B2 SET"
           END-IF
           MOVE "WORLD!" TO WG2
           MOVE "B-SIDE" TO BR2
           MOVE "LONGER" TO BR3B
           SET BP TO NULL
           GOBACK.
       END PROGRAM PB1026XB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1026XC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "pb1026x.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL.
       01 CR1 PIC X(10).
       01 CR2 PIC X DYNAMIC LENGTH LIMIT 20.
       01 CR3.
          05 CR3A PIC 9(3).
          05 CR3B PIC X DYNAMIC LENGTH LIMIT 9.
          05 CR3C PIC X(2).
       01 CP USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT EF
           READ EF
           CLOSE EF
           GOBACK.
       END PROGRAM PB1026XC.
