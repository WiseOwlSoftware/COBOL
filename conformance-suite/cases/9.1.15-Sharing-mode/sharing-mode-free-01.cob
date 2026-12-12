*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb683_open_sharing_no_other
*> rules: [GR-9.1.15-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:9.1.15 — "The SHARING phrase on an OPEN statement overrides
      *> the SHARING clause in the file control entry for establishing the
      *> sharing mode.  If there is no SHARING phrase on the OPEN statement,
      *> the sharing mode is determined by the SHARING clause in the file
      *> control entry."  The companion of pb683_open_sharing_read_only for
      *> the OTHER spelling a clause-less SELECT can acquire at OPEN time
      *> (kb/Work PB683), on all three organizations.
      *>
      *> §2023:9.1.15 GR1 — "The sharing with no other mode specifies exclusive
      *> access to a physical file.  Associating this file connector with the
      *> physical file will be unsuccessful if the physical file is currently
      *> open through other file connectors.  If the OPEN statement is
      *> successful, subsequent requests to open the physical file through
      *> other file connectors before this file connector is closed will be
      *> unsuccessful.  Record locks are ignored."  Four observations, and
      *> the golden makes all four, in both directions:
      *>   OPEN N first  → N='00', then S's plain OPEN is refused  ('61')
      *>   OPEN S first  → S='00', then N's NO OTHER OPEN is refused ('61')
      *>   N's own unphrased READ, which is now routed through the record-
      *>   lock-governed path because N IS a sharing participant, still
      *>   answers '00': the governed route may not invent a conflict where
      *>   the standard says record locks are ignored.
      *> '61' is §2023:9.1.13.9 GR1, "the sharing mode ... is incompatible" —
      *> §2023:14.9.27.4 Table 19's Unsuccessful open cell.
      *>
      *> N's file control entry writes NO SHARING clause and NO LOCK MODE
      *> clause: every sharing fact about it comes from its own OPEN
      *> statement, which is exactly the fact a compile-time governance
      *> predicate could not see.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB683NOO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SS ASSIGN TO "pb683no1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SS-ST.
           SELECT SN ASSIGN TO "pb683no1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SN-ST.
           SELECT RS ASSIGN TO "pb683no2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS RS-ST.
           SELECT RN ASSIGN TO "pb683no2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS RN-ST.
           SELECT IS-F ASSIGN TO "pb683no3.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IS-KEY
               FILE STATUS IS IS-ST.
           SELECT IN-F ASSIGN TO "pb683no3.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IN-KEY
               FILE STATUS IS IN-ST.
       DATA DIVISION.
       FILE SECTION.
       FD SS.
       01 SS-REC PIC X(4).
       FD SN.
       01 SN-REC PIC X(4).
       FD RS.
       01 RS-REC PIC X(4).
       FD RN.
       01 RN-REC PIC X(4).
       FD IS-F.
       01 IS-REC.
          05 IS-KEY PIC X(4).
       FD IN-F.
       01 IN-REC.
          05 IN-KEY PIC X(4).
       WORKING-STORAGE SECTION.
       01 SS-ST PIC XX.
       01 SN-ST PIC XX.
       01 RS-ST PIC XX.
       01 RN-ST PIC XX.
       01 IS-ST PIC XX.
       01 IN-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> ── SEQUENTIAL organization ──────────────────────────────────────
           OPEN OUTPUT SS.
           MOVE "R001" TO SS-REC. WRITE SS-REC.
           MOVE "R002" TO SS-REC. WRITE SS-REC.
           CLOSE SS.
           OPEN INPUT SHARING WITH NO OTHER SN.
           DISPLAY "S-N=" SN-ST.
           OPEN INPUT SS.
           DISPLAY "S-S=" SS-ST.
           READ SN END-READ.
           DISPLAY "S-NR=" SN-ST.
           CLOSE SN.
           OPEN INPUT SS.
           DISPLAY "S-S2=" SS-ST.
           OPEN INPUT SHARING WITH NO OTHER SN.
           DISPLAY "S-N2=" SN-ST.
           CLOSE SS.
      *> ── RELATIVE organization ────────────────────────────────────────
           OPEN OUTPUT RS.
           MOVE "R001" TO RS-REC. WRITE RS-REC.
           MOVE "R002" TO RS-REC. WRITE RS-REC.
           CLOSE RS.
           OPEN INPUT SHARING WITH NO OTHER RN.
           DISPLAY "R-N=" RN-ST.
           OPEN INPUT RS.
           DISPLAY "R-S=" RS-ST.
           READ RN END-READ.
           DISPLAY "R-NR=" RN-ST.
           CLOSE RN.
           OPEN INPUT RS.
           DISPLAY "R-S2=" RS-ST.
           OPEN INPUT SHARING WITH NO OTHER RN.
           DISPLAY "R-N2=" RN-ST.
           CLOSE RS.
      *> ── INDEXED organization ─────────────────────────────────────────
           OPEN OUTPUT IS-F.
           MOVE "K001" TO IS-REC. WRITE IS-REC.
           MOVE "K002" TO IS-REC. WRITE IS-REC.
           CLOSE IS-F.
           OPEN INPUT SHARING WITH NO OTHER IN-F.
           DISPLAY "I-N=" IN-ST.
           OPEN INPUT IS-F.
           DISPLAY "I-S=" IS-ST.
           READ IN-F END-READ.
           DISPLAY "I-NR=" IN-ST.
           CLOSE IN-F.
           OPEN INPUT IS-F.
           DISPLAY "I-S2=" IS-ST.
           OPEN INPUT SHARING WITH NO OTHER IN-F.
           DISPLAY "I-N2=" IN-ST.
           CLOSE IS-F.
           GOBACK.
END PROGRAM PB683NOO.
*>--- test
*> id: pb771_keyed_file_lock_2002
*> rules: [GR-9.1.15-1, GR-9.1.15-2, GR-9.1.15-3]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB771K02.
      *> kb/Work PB771 — ISO 9.1.15's FILE LOCK is owed by EVERY
      *> organization. 9.1.6: "There are three organizations: sequential,
      *> relative, and indexed", and 9.1.15 3) names none of them — "The
      *> successful opening of a file establishes a file lock for the
      *> applicable sharing rules, thereby preventing other run units from
      *> opening that file with incompatible sharing rules."
      *>
      *> RELATIVE and INDEXED held no host handle at all between OPEN and
      *> CLOSE: their whole record store was loaded at the OPEN and rewritten
      *> at the CLOSE through short-lived bookkeeping handles, so SHARING
      *> WITH NO OTHER — 9.1.15 1)'s "exclusive access to a physical file" —
      *> protected a keyed file from nothing outside the run unit. They now
      *> hold one, postured by 9.1.15's three rules and given back at the
      *> CLOSE ("The file lock is removed by an explicit or implicit CLOSE
      *> statement executed for that file connector").
      *>
      *> A file lock is not observable from inside one run unit — it names no
      *> requester — so what a conformance program can and must certify is
      *> the OTHER half of 9.1.15, which taking a handle could silently
      *> break: the gate INSIDE the run unit stays the file connectors and
      *> Table 19, never the operating environment's handle. "Before access
      *> to a shared physical file is allowed through an OPEN statement, the
      *> sharing mode and the open mode of that OPEN statement shall be
      *> allowed by all other file connectors that are currently associated
      *> with the physical file, as described in 9.1.13, I-O status;
      *> 14.9.27, OPEN statement; and Table 19". (The lock ITSELF is measured
      *> from a handle outside the connector by
      *> FileLockPostureDriftTests.EveryOrganizationHoldsALiveFileLockWhileOpen,
      *> which no COBOL program can express.)
      *>
      *> The legs, and where each expected value comes from:
      *>
      *> L1 — RELATIVE, two connectors that declare SHARING WITH ALL OTHER
      *> (RE-DERIVED BY kb/Work PB322: two connectors with NO sharing
      *> specification are SHARING WITH READ ONLY for INPUT and SHARING WITH
      *> NO OTHER for EXTEND, docs/CONFORMANCE.md DOC-A.1-131, and Table 19
      *> refuses that pair), one INPUT and one EXTEND. Table 19 prints
      *> "Normal open" for ALL OTHER / EXTEND against all other / input, so
      *> both opens are '00' (14.9.27.4 GR1 with 9.1.13.2). The WRITE is '00' (14.9.51.4 GR12) and 14.9.51.4 GR29 a)
      *> fixes its record number — "a record number that is one greater than
      *> the highest relative record number existing in the physical file" —
      *> which is 3 over the two seeded records, moved back into the RELATIVE
      *> KEY item by the same rule. The INPUT connector's second READ
      *> delivers the SECOND record: 9.1.12 makes the file position indicator
      *> that connector's own, and a sibling's arrival does not move it.
      *>
      *> L2 — the control that the arbiter is untouched for RELATIVE: against
      *> a connector open SHARING WITH NO OTHER a second OPEN is unsuccessful
      *> with '61' — 9.1.13.9 1) a), "An attempt is made to open a physical
      *> file that is currently open by another file connector in the sharing
      *> with no other mode".
      *>
      *> L3 — INDEXED, the same ALL OTHER declaration with the ACCESS axis
      *> moved: an INPUT connector, then an I-O one at DYNAMIC access.
      *> 9.1.15 3) (SHARING WITH ALL OTHER) "allows concurrent access to a
      *> physical file through other file connectors specifying input, I-O,
      *> or extend mode", so Table 19 prints "Normal open" and both are '00'.
      *> The WRITE is '00' because 14.9.27.4 GR8's Table 20 lists WRITE under
      *> the I-O column for random and dynamic access, and 14.9.51.4 GR39
      *> lets a dynamic-access indexed WRITE release keys in any order.
      *>
      *> L4 — the same '61' control for INDEXED.
      *>
      *> NREL / NIXD — the records in each physical file afterwards, read
      *> back through a fresh OPEN. 14.9.10.4 GR5's "the physical file" is
      *> ONE medium, so a CLOSE persists what the run unit holds rather than
      *> one connector's snapshot: three records each, the two seeded plus
      *> the one released.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-RS ASSIGN TO "pb771r02.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RS-KEY
               FILE STATUS IS RS-ST.
           SELECT F-RA ASSIGN TO "pb771r02.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RA-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS RA-ST.
           SELECT F-RB ASSIGN TO "pb771r02.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RB-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS RB-ST.
           SELECT F-RX ASSIGN TO "pb771r02.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RX-KEY
               SHARING WITH NO OTHER
               FILE STATUS IS RX-ST.
           SELECT F-IS ASSIGN TO "pb771i02.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IS-K
               FILE STATUS IS IS-ST.
           SELECT F-IA ASSIGN TO "pb771i02.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IA-K
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS IA-ST.
           SELECT F-IB ASSIGN TO "pb771i02.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IB-K
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS IB-ST.
           SELECT F-IX ASSIGN TO "pb771i02.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-K
               SHARING WITH NO OTHER
               FILE STATUS IS IX-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F-RS.
       01 RS-REC PIC X(4).
       FD F-RA.
       01 RA-REC PIC X(4).
       FD F-RB.
       01 RB-REC PIC X(4).
       FD F-RX.
       01 RX-REC PIC X(4).
       FD F-IS.
       01 IS-REC.
          05 IS-K  PIC X(4).
          05 IS-D  PIC X(4).
       FD F-IA.
       01 IA-REC.
          05 IA-K  PIC X(4).
          05 IA-D  PIC X(4).
       FD F-IB.
       01 IB-REC.
          05 IB-K  PIC X(4).
          05 IB-D  PIC X(4).
       FD F-IX.
       01 IX-REC.
          05 IX-K  PIC X(4).
          05 IX-D  PIC X(4).
       WORKING-STORAGE SECTION.
       01 RS-ST  PIC XX.
       01 RA-ST  PIC XX.
       01 RB-ST  PIC XX.
       01 RX-ST  PIC XX.
       01 IS-ST  PIC XX.
       01 IA-ST  PIC XX.
       01 IB-ST  PIC XX.
       01 IX-ST  PIC XX.
       01 RS-KEY PIC 9(3) VALUE 0.
       01 RA-KEY PIC 9(3) VALUE 0.
       01 RB-KEY PIC 9(3) VALUE 0.
       01 RX-KEY PIC 9(3) VALUE 0.
       01 NREL   PIC 9 VALUE 0.
       01 NIXD   PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           OPEN OUTPUT F-RS
           MOVE "AAAA" TO RS-REC
           WRITE RS-REC
           MOVE "BBBB" TO RS-REC
           WRITE RS-REC
           CLOSE F-RS

      *> L1 — RELATIVE: the ALL OTHER pair Table 19 permits.
           OPEN INPUT F-RA
           DISPLAY "L1-A=" RA-ST
           READ F-RA
           DISPLAY "L1-R1=" RA-REC " " RA-ST
           OPEN EXTEND F-RB
           DISPLAY "L1-B=" RB-ST
           MOVE "CCCC" TO RB-REC
           WRITE RB-REC
           DISPLAY "L1-W=" RB-ST " L1-K=" RB-KEY
           READ F-RA
           DISPLAY "L1-R2=" RA-REC " " RA-ST
           CLOSE F-RB
           CLOSE F-RA

      *> L2 — RELATIVE: SHARING WITH NO OTHER is still exclusive.
           OPEN INPUT F-RX
           DISPLAY "L2-X=" RX-ST
           OPEN INPUT F-RA
           DISPLAY "L2-A=" RA-ST
           CLOSE F-RX

           OPEN OUTPUT F-IS
           MOVE "K001AAAA" TO IS-REC
           WRITE IS-REC
           MOVE "K002BBBB" TO IS-REC
           WRITE IS-REC
           CLOSE F-IS

      *> L3 — INDEXED: an INPUT connector, then an I-O one that releases.
           OPEN INPUT F-IB
           DISPLAY "L3-B=" IB-ST
           OPEN I-O F-IA
           DISPLAY "L3-A=" IA-ST
           MOVE "K003CCCC" TO IA-REC
           WRITE IA-REC
           DISPLAY "L3-W=" IA-ST
           CLOSE F-IA
           CLOSE F-IB

      *> L4 — INDEXED: the same '61' control.
           OPEN INPUT F-IX
           DISPLAY "L4-X=" IX-ST
           OPEN INPUT F-IB
           DISPLAY "L4-B=" IB-ST
           CLOSE F-IX

           OPEN INPUT F-RS
           PERFORM 10 TIMES
               READ F-RS
                   AT END EXIT PERFORM
               END-READ
               ADD 1 TO NREL
           END-PERFORM
           CLOSE F-RS
           OPEN INPUT F-IS
           PERFORM 10 TIMES
               READ F-IS
                   AT END EXIT PERFORM
               END-READ
               ADD 1 TO NIXD
           END-PERFORM
           CLOSE F-IS
           DISPLAY "NREL=" NREL " NIXD=" NIXD
           GOBACK.
END PROGRAM PB771K02.
*>--- test
*> id: pb771_keyed_file_lock_2023
*> rules: [GR-9.1.15-1, GR-9.1.15-2, GR-9.1.15-3]
*> accept: [2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB771KEY.
      *> kb/Work PB771 — ISO 9.1.15's FILE LOCK is owed by EVERY
      *> organization. 9.1.6: "There are three organizations: sequential,
      *> relative, and indexed", and 9.1.15 3) names none of them — "The
      *> successful opening of a file establishes a file lock for the
      *> applicable sharing rules, thereby preventing other run units from
      *> opening that file with incompatible sharing rules."
      *>
      *> RELATIVE and INDEXED held no host handle at all between OPEN and
      *> CLOSE: their whole record store was loaded at the OPEN and rewritten
      *> at the CLOSE through short-lived bookkeeping handles, so SHARING
      *> WITH NO OTHER — 9.1.15 1)'s "exclusive access to a physical file" —
      *> protected a keyed file from nothing outside the run unit. They now
      *> hold one, postured by 9.1.15's three rules and given back at the
      *> CLOSE ("The file lock is removed by an explicit or implicit CLOSE
      *> statement executed for that file connector").
      *>
      *> A file lock is not observable from inside one run unit — it names no
      *> requester — so what a conformance program can and must certify is
      *> the OTHER half of 9.1.15, which taking a handle could silently
      *> break: the gate INSIDE the run unit stays the file connectors and
      *> Table 19, never the operating environment's handle. "Before access
      *> to a shared physical file is allowed through an OPEN statement, the
      *> sharing mode and the open mode of that OPEN statement shall be
      *> allowed by all other file connectors that are currently associated
      *> with the physical file, as described in 9.1.13, I-O status;
      *> 14.9.27, OPEN statement; and Table 19". (The lock ITSELF is measured
      *> from a handle outside the connector by
      *> FileLockPostureDriftTests.EveryOrganizationHoldsALiveFileLockWhileOpen,
      *> which no COBOL program can express.)
      *>
      *> The legs, and where each expected value comes from:
      *>
      *> L1 — RELATIVE, two connectors that declare SHARING WITH ALL OTHER
      *> (RE-DERIVED BY kb/Work PB322: two connectors with NO sharing
      *> specification are SHARING WITH READ ONLY for INPUT and SHARING WITH
      *> NO OTHER for EXTEND, docs/CONFORMANCE.md DOC-A.1-131, and Table 19
      *> refuses that pair), one INPUT and one EXTEND. Table 19 prints
      *> "Normal open" for ALL OTHER / EXTEND against all other / input, so
      *> both opens are '00' (14.9.27.4 GR1 with 9.1.13.2). The WRITE is '00' (14.9.51.4 GR12) and 14.9.51.4 GR29 a)
      *> fixes its record number — "a record number that is one greater than
      *> the highest relative record number existing in the physical file" —
      *> which is 3 over the two seeded records, moved back into the RELATIVE
      *> KEY item by the same rule. The INPUT connector's second READ
      *> delivers the SECOND record: 9.1.12 makes the file position indicator
      *> that connector's own, and a sibling's arrival does not move it.
      *>
      *> L2 — the control that the arbiter is untouched for RELATIVE: against
      *> a connector open SHARING WITH NO OTHER a second OPEN is unsuccessful
      *> with '61' — 9.1.13.9 1) a), "An attempt is made to open a physical
      *> file that is currently open by another file connector in the sharing
      *> with no other mode".
      *>
      *> L3 — INDEXED, the same ALL OTHER declaration with the ACCESS axis
      *> moved: an INPUT connector, then an I-O one at DYNAMIC access.
      *> 9.1.15 3) (SHARING WITH ALL OTHER) "allows concurrent access to a
      *> physical file through other file connectors specifying input, I-O,
      *> or extend mode", so Table 19 prints "Normal open" and both are '00'.
      *> The WRITE is '00' because 14.9.27.4 GR8's Table 20 lists WRITE under
      *> the I-O column for random and dynamic access, and 14.9.51.4 GR39
      *> lets a dynamic-access indexed WRITE release keys in any order.
      *>
      *> L4 — the same '61' control for INDEXED.
      *>
      *> NREL / NIXD — the records in each physical file afterwards, read
      *> back through a fresh OPEN. 14.9.10.4 GR5's "the physical file" is
      *> ONE medium, so a CLOSE persists what the run unit holds rather than
      *> one connector's snapshot: three records each, the two seeded plus
      *> the one released.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-RS ASSIGN TO "pb771rel.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RS-KEY
               FILE STATUS IS RS-ST.
           SELECT F-RA ASSIGN TO "pb771rel.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RA-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS RA-ST.
           SELECT F-RB ASSIGN TO "pb771rel.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RB-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS RB-ST.
           SELECT F-RX ASSIGN TO "pb771rel.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RX-KEY
               SHARING WITH NO OTHER
               FILE STATUS IS RX-ST.
           SELECT F-IS ASSIGN TO "pb771ixd.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IS-K
               FILE STATUS IS IS-ST.
           SELECT F-IA ASSIGN TO "pb771ixd.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IA-K
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS IA-ST.
           SELECT F-IB ASSIGN TO "pb771ixd.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IB-K
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS IB-ST.
           SELECT F-IX ASSIGN TO "pb771ixd.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-K
               SHARING WITH NO OTHER
               FILE STATUS IS IX-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F-RS.
       01 RS-REC PIC X(4).
       FD F-RA.
       01 RA-REC PIC X(4).
       FD F-RB.
       01 RB-REC PIC X(4).
       FD F-RX.
       01 RX-REC PIC X(4).
       FD F-IS.
       01 IS-REC.
          05 IS-K  PIC X(4).
          05 IS-D  PIC X(4).
       FD F-IA.
       01 IA-REC.
          05 IA-K  PIC X(4).
          05 IA-D  PIC X(4).
       FD F-IB.
       01 IB-REC.
          05 IB-K  PIC X(4).
          05 IB-D  PIC X(4).
       FD F-IX.
       01 IX-REC.
          05 IX-K  PIC X(4).
          05 IX-D  PIC X(4).
       WORKING-STORAGE SECTION.
       01 RS-ST  PIC XX.
       01 RA-ST  PIC XX.
       01 RB-ST  PIC XX.
       01 RX-ST  PIC XX.
       01 IS-ST  PIC XX.
       01 IA-ST  PIC XX.
       01 IB-ST  PIC XX.
       01 IX-ST  PIC XX.
       01 RS-KEY PIC 9(3) VALUE 0.
       01 RA-KEY PIC 9(3) VALUE 0.
       01 RB-KEY PIC 9(3) VALUE 0.
       01 RX-KEY PIC 9(3) VALUE 0.
       01 NREL   PIC 9 VALUE 0.
       01 NIXD   PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           OPEN OUTPUT F-RS
           MOVE "AAAA" TO RS-REC
           WRITE RS-REC
           MOVE "BBBB" TO RS-REC
           WRITE RS-REC
           CLOSE F-RS

      *> L1 — RELATIVE: the ALL OTHER pair Table 19 permits.
           OPEN INPUT F-RA
           DISPLAY "L1-A=" RA-ST
           READ F-RA
           DISPLAY "L1-R1=" RA-REC " " RA-ST
           OPEN EXTEND F-RB
           DISPLAY "L1-B=" RB-ST
           MOVE "CCCC" TO RB-REC
           WRITE RB-REC
           DISPLAY "L1-W=" RB-ST " L1-K=" RB-KEY
           READ F-RA
           DISPLAY "L1-R2=" RA-REC " " RA-ST
           CLOSE F-RB
           CLOSE F-RA

      *> L2 — RELATIVE: SHARING WITH NO OTHER is still exclusive.
           OPEN INPUT F-RX
           DISPLAY "L2-X=" RX-ST
           OPEN INPUT F-RA
           DISPLAY "L2-A=" RA-ST
           CLOSE F-RX

           OPEN OUTPUT F-IS
           MOVE "K001AAAA" TO IS-REC
           WRITE IS-REC
           MOVE "K002BBBB" TO IS-REC
           WRITE IS-REC
           CLOSE F-IS

      *> L3 — INDEXED: an INPUT connector, then an I-O one that releases.
           OPEN INPUT F-IB
           DISPLAY "L3-B=" IB-ST
           OPEN I-O F-IA
           DISPLAY "L3-A=" IA-ST
           MOVE "K003CCCC" TO IA-REC
           WRITE IA-REC
           DISPLAY "L3-W=" IA-ST
           CLOSE F-IA
           CLOSE F-IB

      *> L4 — INDEXED: the same '61' control.
           OPEN INPUT F-IX
           DISPLAY "L4-X=" IX-ST
           OPEN INPUT F-IB
           DISPLAY "L4-B=" IB-ST
           CLOSE F-IX

           OPEN INPUT F-RS
           PERFORM 10 TIMES
               READ F-RS
                   AT END EXIT PERFORM
               END-READ
               ADD 1 TO NREL
           END-PERFORM
           CLOSE F-RS
           OPEN INPUT F-IS
           PERFORM 10 TIMES
               READ F-IS
                   AT END EXIT PERFORM
               END-READ
               ADD 1 TO NIXD
           END-PERFORM
           CLOSE F-IS
           DISPLAY "NREL=" NREL " NIXD=" NIXD
           GOBACK.
END PROGRAM PB771KEY.
*>--- test
*> id: pb740_clauseless_share_2002
*> rules: [GR-9.1.15-1, GR-9.1.15-3, GR-14.9.27.4-4]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB740S02.
      *> kb/Work PB740 — the operating environment's share mode is ISO
      *> 9.1.15's FILE LOCK, and it may not add a second gate inside the run
      *> unit. 9.1.15 names both audiences: "Multiple paths of access may
      *> exist in the same runtime element, contained elements, separate
      *> runtime elements within the same run unit, or runtime elements in
      *> different run units", and for the paths inside this run unit the
      *> gate is stated exactly — "Before access to a shared physical file is
      *> allowed through an OPEN statement, the sharing mode and the open
      *> mode of that OPEN statement shall be allowed by all other file
      *> connectors that are currently associated with the physical file, as
      *> described in 9.1.13, I-O status; 14.9.27, OPEN statement; and Table
      *> 19". For the other run units it is the file lock: "The successful
      *> opening of a file establishes a file lock for the applicable sharing
      *> rules, thereby preventing other run units from opening that file
      *> with incompatible sharing rules."
      *>
      *> RE-DERIVED BY kb/Work PB322 (determination A). This golden was
      *> written when a connector with no SHARING specification had an
      *> UNDETERMINED sharing mode that the arbiter treated as permissive,
      *> so two clause-less connectors (INPUT + EXTEND) shared the file.
      *> 9.1.15's implementor default is now determined — OPEN INPUT is
      *> SHARING WITH READ ONLY and OPEN OUTPUT / I-O / EXTEND are SHARING
      *> WITH NO OTHER (docs/CONFORMANCE.md DOC-A.1-77, DOC-A.1-131) — so
      *> that pair is refused '61' (see 2002/pb322_default_sharing_by_open_mode).
      *> The pair Table 19 permits is the one both connectors DECLARE:
      *> F-A and F-B below write SHARING WITH ALL OTHER with the LOCK MODE
      *> clause 14.9.27.3 SR8 couples to it, and every status below is the
      *> same. The file keeps its name for the inventory rows that cite it.
      *>
      *> The three legs, and where each expected value comes from:
      *>
      *> L1 — two connectors that declare SHARING WITH ALL OTHER, one INPUT
      *> and one EXTEND. Table 19 gives row "ALL OTHER / extend I-O" against
      *> column "all other / input" a "Normal open", so
      *> 14.9.27.4 GR1 with 9.1.13.2 makes both opens '00'. The WRITE is '00'
      *> (14.9.51.4 GR12, "The successful execution of a WRITE statement
      *> releases a logical record to the operating environment"). The
      *> INPUT connector's second READ delivers the SECOND record: 9.1.12
      *> makes the file position indicator that connector's own, and the
      *> arrival of a sibling does not move it.
      *>
      *> L2 — the control that the arbiter itself is untouched: against a
      *> connector open SHARING WITH NO OTHER, a second OPEN is unsuccessful
      *> with '61' — 9.1.13.9 1) a), "An attempt is made to open a physical
      *> file that is currently open by another file connector in the sharing
      *> with no other mode".
      *>
      *> L3 — two ALL OTHER connectors both open EXTEND, permitted by the
      *> same table cell as L1 (row ALL OTHER / extend I-O against column
      *> all other / extend I-O output). 14.9.51.4 GR19: "If two or more file connectors
      *> for a sequential file add records by sharing the physical file after
      *> opening it in extend mode, the added records follow the records
      *> present in the physical file when it was opened, but are otherwise
      *> in an undefined order" — so BOTH records shall be in the file and
      *> only their relative order is undefined, which is why this leg counts
      *> and searches instead of reading positionally.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-S ASSIGN TO "pb740s02.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS S-ST.
           SELECT F-A ASSIGN TO "pb740s02.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS A-ST.
           SELECT F-B ASSIGN TO "pb740s02.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS B-ST.
           SELECT F-X ASSIGN TO "pb740s02.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER
               FILE STATUS IS X-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F-S.
       01 S-REC PIC X(4).
       FD F-A.
       01 A-REC PIC X(4).
       FD F-B.
       01 B-REC PIC X(4).
       FD F-X.
       01 X-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 S-ST   PIC XX.
       01 A-ST   PIC XX.
       01 B-ST   PIC XX.
       01 X-ST   PIC XX.
       01 N      PIC 9 VALUE 0.
       01 SEEN-P PIC X VALUE "N".
       01 SEEN-Q PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT F-S
           MOVE "AAAA" TO S-REC
           WRITE S-REC
           MOVE "BBBB" TO S-REC
           WRITE S-REC
           CLOSE F-S

      *> L1 — the pair Table 19 permits and the host used to refuse.
           OPEN INPUT F-A
           DISPLAY "L1-A=" A-ST
           READ F-A
           DISPLAY "L1-R1=" A-REC " " A-ST
           OPEN EXTEND F-B
           DISPLAY "L1-B=" B-ST
           MOVE "CCCC" TO B-REC
           WRITE B-REC
           DISPLAY "L1-W=" B-ST
           READ F-A
           DISPLAY "L1-R2=" A-REC " " A-ST
           CLOSE F-B
           CLOSE F-A

      *> L2 — SHARING WITH NO OTHER is still exclusive to the arbiter.
           OPEN INPUT F-X
           DISPLAY "L2-X=" X-ST
           OPEN INPUT F-A
           DISPLAY "L2-A=" A-ST
           CLOSE F-X

      *> L3 — two appenders on one physical file; neither record is lost.
           OPEN EXTEND F-A
           OPEN EXTEND F-B
           DISPLAY "L3-A=" A-ST " L3-B=" B-ST
           MOVE "PPPP" TO A-REC
           WRITE A-REC
           MOVE "QQQQ" TO B-REC
           WRITE B-REC
           DISPLAY "L3-WA=" A-ST " L3-WB=" B-ST
           CLOSE F-A
           CLOSE F-B

           OPEN INPUT F-S
           PERFORM 10 TIMES
               READ F-S
                   AT END EXIT PERFORM
               END-READ
               ADD 1 TO N
               IF S-REC = "PPPP" MOVE "Y" TO SEEN-P END-IF
               IF S-REC = "QQQQ" MOVE "Y" TO SEEN-Q END-IF
           END-PERFORM
           CLOSE F-S
           DISPLAY "N=" N " P=" SEEN-P " Q=" SEEN-Q
           GOBACK.
END PROGRAM PB740S02.
*>--- test
*> id: pb740_clauseless_share_2023
*> rules: [GR-9.1.15-1, GR-9.1.15-3, GR-14.9.27.4-4]
*> accept: [2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB740SHR.
      *> kb/Work PB740 — the operating environment's share mode is ISO
      *> 9.1.15's FILE LOCK, and it may not add a second gate inside the run
      *> unit. 9.1.15 names both audiences: "Multiple paths of access may
      *> exist in the same runtime element, contained elements, separate
      *> runtime elements within the same run unit, or runtime elements in
      *> different run units", and for the paths inside this run unit the
      *> gate is stated exactly — "Before access to a shared physical file is
      *> allowed through an OPEN statement, the sharing mode and the open
      *> mode of that OPEN statement shall be allowed by all other file
      *> connectors that are currently associated with the physical file, as
      *> described in 9.1.13, I-O status; 14.9.27, OPEN statement; and Table
      *> 19". For the other run units it is the file lock: "The successful
      *> opening of a file establishes a file lock for the applicable sharing
      *> rules, thereby preventing other run units from opening that file
      *> with incompatible sharing rules."
      *>
      *> RE-DERIVED BY kb/Work PB322 (determination A). This golden was
      *> written when a connector with no SHARING specification had an
      *> UNDETERMINED sharing mode that the arbiter treated as permissive,
      *> so two clause-less connectors (INPUT + EXTEND) shared the file.
      *> 9.1.15's implementor default is now determined — OPEN INPUT is
      *> SHARING WITH READ ONLY and OPEN OUTPUT / I-O / EXTEND are SHARING
      *> WITH NO OTHER (docs/CONFORMANCE.md DOC-A.1-77, DOC-A.1-131) — so
      *> that pair is refused '61' (see 2002/pb322_default_sharing_by_open_mode).
      *> The pair Table 19 permits is the one both connectors DECLARE:
      *> F-A and F-B below write SHARING WITH ALL OTHER with the LOCK MODE
      *> clause 14.9.27.3 SR8 couples to it, and every status below is the
      *> same. The file keeps its name for the inventory rows that cite it.
      *>
      *> The three legs, and where each expected value comes from:
      *>
      *> L1 — two connectors that declare SHARING WITH ALL OTHER, one INPUT
      *> and one EXTEND. Table 19 gives row "ALL OTHER / extend I-O" against
      *> column "all other / input" a "Normal open", so
      *> 14.9.27.4 GR1 with 9.1.13.2 makes both opens '00'. The WRITE is '00'
      *> (14.9.51.4 GR12, "The successful execution of a WRITE statement
      *> releases a logical record to the operating environment"). The
      *> INPUT connector's second READ delivers the SECOND record: 9.1.12
      *> makes the file position indicator that connector's own, and the
      *> arrival of a sibling does not move it.
      *>
      *> L2 — the control that the arbiter itself is untouched: against a
      *> connector open SHARING WITH NO OTHER, a second OPEN is unsuccessful
      *> with '61' — 9.1.13.9 1) a), "An attempt is made to open a physical
      *> file that is currently open by another file connector in the sharing
      *> with no other mode".
      *>
      *> L3 — two ALL OTHER connectors both open EXTEND, permitted by the
      *> same table cell as L1 (row ALL OTHER / extend I-O against column
      *> all other / extend I-O output). 14.9.51.4 GR19: "If two or more file connectors
      *> for a sequential file add records by sharing the physical file after
      *> opening it in extend mode, the added records follow the records
      *> present in the physical file when it was opened, but are otherwise
      *> in an undefined order" — so BOTH records shall be in the file and
      *> only their relative order is undefined, which is why this leg counts
      *> and searches instead of reading positionally.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-S ASSIGN TO "pb740shr.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS S-ST.
           SELECT F-A ASSIGN TO "pb740shr.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS A-ST.
           SELECT F-B ASSIGN TO "pb740shr.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS B-ST.
           SELECT F-X ASSIGN TO "pb740shr.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER
               FILE STATUS IS X-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F-S.
       01 S-REC PIC X(4).
       FD F-A.
       01 A-REC PIC X(4).
       FD F-B.
       01 B-REC PIC X(4).
       FD F-X.
       01 X-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 S-ST   PIC XX.
       01 A-ST   PIC XX.
       01 B-ST   PIC XX.
       01 X-ST   PIC XX.
       01 N      PIC 9 VALUE 0.
       01 SEEN-P PIC X VALUE "N".
       01 SEEN-Q PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT F-S
           MOVE "AAAA" TO S-REC
           WRITE S-REC
           MOVE "BBBB" TO S-REC
           WRITE S-REC
           CLOSE F-S

      *> L1 — the pair Table 19 permits and the host used to refuse.
           OPEN INPUT F-A
           DISPLAY "L1-A=" A-ST
           READ F-A
           DISPLAY "L1-R1=" A-REC " " A-ST
           OPEN EXTEND F-B
           DISPLAY "L1-B=" B-ST
           MOVE "CCCC" TO B-REC
           WRITE B-REC
           DISPLAY "L1-W=" B-ST
           READ F-A
           DISPLAY "L1-R2=" A-REC " " A-ST
           CLOSE F-B
           CLOSE F-A

      *> L2 — SHARING WITH NO OTHER is still exclusive to the arbiter.
           OPEN INPUT F-X
           DISPLAY "L2-X=" X-ST
           OPEN INPUT F-A
           DISPLAY "L2-A=" A-ST
           CLOSE F-X

      *> L3 — two appenders on one physical file; neither record is lost.
           OPEN EXTEND F-A
           OPEN EXTEND F-B
           DISPLAY "L3-A=" A-ST " L3-B=" B-ST
           MOVE "PPPP" TO A-REC
           WRITE A-REC
           MOVE "QQQQ" TO B-REC
           WRITE B-REC
           DISPLAY "L3-WA=" A-ST " L3-WB=" B-ST
           CLOSE F-A
           CLOSE F-B

           OPEN INPUT F-S
           PERFORM 10 TIMES
               READ F-S
                   AT END EXIT PERFORM
               END-READ
               ADD 1 TO N
               IF S-REC = "PPPP" MOVE "Y" TO SEEN-P END-IF
               IF S-REC = "QQQQ" MOVE "Y" TO SEEN-Q END-IF
           END-PERFORM
           CLOSE F-S
           DISPLAY "N=" N " P=" SEEN-P " Q=" SEEN-Q
           GOBACK.
END PROGRAM PB740SHR.
*>--- test
*> id: pb683_open_sharing_read_only
*> rules: [GR-9.1.15-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:9.1.15 — "The SHARING phrase on an OPEN statement overrides
      *> the SHARING clause in the file control entry for establishing the
      *> sharing mode."  A connector whose SELECT declares NEITHER a SHARING
      *> clause NOR a LOCK MODE clause is therefore open FOR FILE SHARING
      *> when its own OPEN statement writes SHARING WITH READ ONLY, and
      *> §2023:9.1.15 GR2 says of that mode "Record locks are in effect".
      *> §2023:9.1.16 — "While locked by a given file connector, a record is not
      *> accessible to another file connector in the same or a different run
      *> unit, except by the execution of a READ statement with the IGNORING
      *> LOCK phrase."  So the READ below is refused, and §2023:14.9.30.4 GR9/GR10
      *> b) price the refusal: "A value is placed into the I-O status
      *> associated with file-name-1 to indicate the record operation
      *> conflict condition" — '51' (§2023:9.1.13.8 GR1), and no record is made
      *> available (GR10 c).
      *>
      *> ⛔ WHY THIS GOLDEN EXISTS (kb/Work PB683).  Every operand of that
      *> derivation is a RUN-TIME fact.  The emitter used to decide record-
      *> lock governance from the file control entry and the statement's own
      *> phrases — both compile-time facts — and routed an unphrased READ on
      *> a connector like B or C to an UNGOVERNED runtime entry, which
      *> answered '00' and handed over a record another connector had locked.
      *> Leg C is the discriminator that made the defect unmistakable: RETRY
      *> 0 TIMES is a behavioural NO-OP by §2023:14.7.9.3 GR4a — "If the RETRY
      *> phrase is not specified or the result of the evaluation of
      *> arithmetic-expression-1 or arithmetic-expression-2 is negative or
      *> zero, the statement is unsuccessful" — yet writing it changed the
      *> answer from '00' to '51', because the compile-time predicate could
      *> see the RETRY phrase and could not see the OPEN's SHARING phrase.
      *> B and C shall now agree, on all three organizations.
      *>
      *> Each leg is one physical file with two connectors.  A carries the
      *> clauses (SHARING WITH ALL OTHER needs a LOCK MODE clause by
      *> §2023:14.9.27.3 SR8) and locks the first record with an explicit WITH
      *> LOCK phrase, legal under MANUAL locking (§2023:12.4.5.9.4 GR5).  B and C
      *> carry NO sharing or locking clause at all and become sharing
      *> participants only through their own OPEN statement.  Table 19
      *> permits the opens: A is INPUT, and §2023:9.1.15 GR2 refuses a READ
      *> ONLY connector only when another connector's "open mode is other
      *> than input".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB683RDO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SA ASSIGN TO "pb683ro1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SA-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT SB ASSIGN TO "pb683ro1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SB-ST.
           SELECT SC ASSIGN TO "pb683ro1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SC-ST.
           SELECT RA ASSIGN TO "pb683ro2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS RA-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT RB ASSIGN TO "pb683ro2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS RB-ST.
           SELECT RC ASSIGN TO "pb683ro2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS RC-ST.
           SELECT IA ASSIGN TO "pb683ro3.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IA-KEY
               FILE STATUS IS IA-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT IB ASSIGN TO "pb683ro3.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IB-KEY
               FILE STATUS IS IB-ST.
           SELECT IC ASSIGN TO "pb683ro3.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IC-KEY
               FILE STATUS IS IC-ST.
       DATA DIVISION.
       FILE SECTION.
       FD SA.
       01 SA-REC PIC X(4).
       FD SB.
       01 SB-REC PIC X(4).
       FD SC.
       01 SC-REC PIC X(4).
       FD RA.
       01 RA-REC PIC X(4).
       FD RB.
       01 RB-REC PIC X(4).
       FD RC.
       01 RC-REC PIC X(4).
       FD IA.
       01 IA-REC.
          05 IA-KEY PIC X(4).
       FD IB.
       01 IB-REC.
          05 IB-KEY PIC X(4).
       FD IC.
       01 IC-REC.
          05 IC-KEY PIC X(4).
       WORKING-STORAGE SECTION.
       01 SA-ST PIC XX.
       01 SB-ST PIC XX.
       01 SC-ST PIC XX.
       01 RA-ST PIC XX.
       01 RB-ST PIC XX.
       01 RC-ST PIC XX.
       01 IA-ST PIC XX.
       01 IB-ST PIC XX.
       01 IC-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> ── SEQUENTIAL organization ──────────────────────────────────────
           OPEN OUTPUT SA.
           MOVE "R001" TO SA-REC. WRITE SA-REC.
           MOVE "R002" TO SA-REC. WRITE SA-REC.
           CLOSE SA.
           OPEN INPUT SA.
           READ SA WITH LOCK END-READ.
           DISPLAY "S-A=" SA-ST.
           OPEN INPUT SHARING WITH READ ONLY SB.
           DISPLAY "S-OB=" SB-ST.
           READ SB END-READ.
           DISPLAY "S-B=" SB-ST.
           OPEN INPUT SHARING WITH READ ONLY SC.
           READ SC RETRY 0 TIMES END-READ.
           DISPLAY "S-C=" SC-ST.
           CLOSE SA. CLOSE SB. CLOSE SC.
      *> ── RELATIVE organization ────────────────────────────────────────
           OPEN OUTPUT RA.
           MOVE "R001" TO RA-REC. WRITE RA-REC.
           MOVE "R002" TO RA-REC. WRITE RA-REC.
           CLOSE RA.
           OPEN INPUT RA.
           READ RA WITH LOCK END-READ.
           DISPLAY "R-A=" RA-ST.
           OPEN INPUT SHARING WITH READ ONLY RB.
           DISPLAY "R-OB=" RB-ST.
           READ RB END-READ.
           DISPLAY "R-B=" RB-ST.
           OPEN INPUT SHARING WITH READ ONLY RC.
           READ RC RETRY 0 TIMES END-READ.
           DISPLAY "R-C=" RC-ST.
           CLOSE RA. CLOSE RB. CLOSE RC.
      *> ── INDEXED organization ─────────────────────────────────────────
           OPEN OUTPUT IA.
           MOVE "K001" TO IA-REC. WRITE IA-REC.
           MOVE "K002" TO IA-REC. WRITE IA-REC.
           CLOSE IA.
           OPEN INPUT IA.
           READ IA WITH LOCK END-READ.
           DISPLAY "I-A=" IA-ST.
           OPEN INPUT SHARING WITH READ ONLY IB.
           DISPLAY "I-OB=" IB-ST.
           READ IB END-READ.
           DISPLAY "I-B=" IB-ST.
           OPEN INPUT SHARING WITH READ ONLY IC.
           READ IC RETRY 0 TIMES END-READ.
           DISPLAY "I-C=" IC-ST.
           CLOSE IA. CLOSE IB. CLOSE IC.
           GOBACK.
END PROGRAM PB683RDO.
*>--- test
*> id: pb321_default_sharing_arbitration
*> rules: [GR-9.1.15-3, GR-14.9.27.4-4]
*> accept: [2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB321DEF.
      *> kb/Work PB321 — a file connector that writes NEITHER a SHARING
      *> clause nor an OPEN SHARING phrase still takes part in the ISO
      *> 14.9.27.4 Table 19 arbitration. 9.1.15 puts the gate on the
      *> physical file, not on the connectors that opted in: "Before access
      *> to a shared physical file is allowed through an OPEN statement, the
      *> sharing mode and the open mode of that OPEN statement shall be
      *> allowed by all other file connectors that are currently associated
      *> with the physical file".
      *>
      *> Such a connector's sharing mode is 9.1.15's implementor default
      *> ("If no specification is made in either location, the implementor
      *> defines the sharing mode in which the file is opened"), which
      *> WiseOwl COBOL has not yet defined (kb/Work PB322). The arbitration
      *> therefore answers a conflict only where EVERY sharing mode the
      *> standard offers gives Table 19's "Unsuccessful open" — which for two
      *> undetermined connectors is exactly 9.1.13.9 1) e), the sub-case that
      *> names no sharing mode at all: "An attempt is made to open a physical
      *> file in the output mode and the physical file is currently open by
      *> another file connector."
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-SEED ASSIGN TO "pb321def.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SEED-ST.
           SELECT F-A ASSIGN TO "pb321def.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS A-ST.
           SELECT F-B ASSIGN TO "pb321def.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS B-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F-SEED.
       01 SEED-REC PIC X(9).
       FD F-A.
       01 A-REC    PIC X(9).
       FD F-B.
       01 B-REC    PIC X(9).
       WORKING-STORAGE SECTION.
       01 SEED-ST  PIC XX.
       01 A-ST     PIC XX.
       01 B-ST     PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F-SEED.
           MOVE "SEEDVALUE" TO SEED-REC.
           WRITE SEED-REC.
           CLOSE F-SEED.
      *> Two INPUT readers: no candidate sharing mode makes this a conflict
      *> (Table 19 row SHARING WITH ALL OTHER / INPUT is "Normal open" in
      *> four of five columns), so the standard does not settle it against
      *> them and both opens succeed.
           OPEN INPUT F-A.
           OPEN INPUT F-B.
           DISPLAY "II-A=" A-ST " II-B=" B-ST.
           CLOSE F-A.
           CLOSE F-B.
      *> The OUTPUT request loses against ANY existing connector — every
      *> OUTPUT row of Table 19 is "Unsuccessful open" in all five columns.
           OPEN INPUT F-A.
           OPEN OUTPUT F-B.
           DISPLAY "IO-A=" A-ST " IO-B=" B-ST.
      *> 14.9.27.4 GR25 — "If the execution of the OPEN statement is
      *> unsuccessful, the file is not affected": the refused OPEN OUTPUT
      *> truncated nothing, so F-A still reads the seed record.
           READ F-A.
           DISPLAY "GR25-REC=" A-REC " ST=" A-ST.
           CLOSE F-A.
      *> 9.1.15 — "The file lock is removed by an explicit or implicit CLOSE
      *> statement executed for that file connector": with F-A closed the
      *> same OPEN OUTPUT now succeeds.
           OPEN OUTPUT F-B.
           DISPLAY "AFTER-CLOSE-B=" B-ST.
           CLOSE F-B.
           GOBACK.
END PROGRAM PB321DEF.
