*>--- conformance-case
*> id: intrinsics_boolean_conv
*> rules: [GR-15.2-2, AR-15.3-3, RV-15.13.4-1, AR-15.45.3-1, RV-15.45.4-1, FMT-15.13.2, FMT-15.45.2,
*>    2002-FMT-15.11.1, 2002-RV-15.11.3-1, 2002-FMT-15.35.1, 2002-AR-15.35.2-1,
*>    2014-RV-15.12.3-1, 2014-AR-15.41.2-1, 2002-RV-15.35.3-1]
*> accept: [2002, 2014]
*> source-format: free
*>---
      *> ISO §2023:15.13 BOOLEAN-OF-INTEGER / §2023:15.45 INTEGER-OF-BOOLEAN — the boolean-conversion pair (P11 Step 2).
      *> Values hand-derived in docs/rearchitecture/PHASE-11-scout-notes.md (spec:boolean): §2023:15.13.4 RV1 —
      *> rightmost boolean position = low-order binary digit, zero-filled or TRUNCATED ON THE LEFT to
      *> argument-2 positions (truncation is NORMAL: Annex D.10's 544 → low-6-bits worked example); the MOVE
      *> into a longer PIC 1(n) receiver then right-zero-fills (§2023:14.6.8.6 — the OPPOSITE end). §2023:15.45.4 RV1 —
      *> the unsigned binary value of the whole bit configuration, MSB first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P11BOOLCONV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIT-8      PIC 1(8) USAGE BIT.
       01 INT-ITEM   PIC 9(5) VALUE 544.
       01 N-3        PIC 9(3).
       01 N-5        PIC 9(5).
       01  N-3-E PIC ZZ9.
       01  N-5-E PIC ZZZZ9.
       01  BIT-8-E PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
      *> §2023:15.13.4 RV1 exact fit: 5 = 101 over 8 positions, left zero-fill.
           MOVE FUNCTION BOOLEAN-OF-INTEGER(5, 8) TO BIT-8
           IF BIT-8 = B"00000101" DISPLAY "T1=OK"
              ELSE
              MOVE BIT-8 TO BIT-8-E
              DISPLAY "T1=" BIT-8-E END-IF
      *> Annex D.10: 544 = 0b1000100000 → the low 6 bits B"100000"; the MOVE into PIC 1(8)
      *> left-justifies and right-zero-fills (§2023:14.6.8.6) → B"10000000".
           MOVE FUNCTION BOOLEAN-OF-INTEGER(INT-ITEM, 6) TO BIT-8
           IF BIT-8 = B"10000000" DISPLAY "T2=OK"
              ELSE
              MOVE BIT-8 TO BIT-8-E
              DISPLAY "T2=" BIT-8-E END-IF
      *> §2023:15.45.4 RV1 MSB-first: B"10000000" = 128 (an LSB-first bug would yield 1).
           COMPUTE N-3 = FUNCTION INTEGER-OF-BOOLEAN(BIT-8)
           MOVE N-3 TO N-3-E
           DISPLAY "T3=" N-3-E
      *> §2023:15.45.4 RV1 over a boolean literal argument (§2023:15.3 AR3).
           COMPUTE N-3 = FUNCTION INTEGER-OF-BOOLEAN(B"00000101")
           MOVE N-3 TO N-3-E
           DISPLAY "T4=" N-3-E
      *> Round-trip identity for 0 <= n < 2^k (§2023:15.13.4 RV1 ∘ §2023:15.45.4 RV1, both unsigned MSB-first).
           COMPUTE N-5 = FUNCTION INTEGER-OF-BOOLEAN(
               FUNCTION BOOLEAN-OF-INTEGER(200, 8))
           MOVE N-5 TO N-5-E
           DISPLAY "T5=" N-5-E
      *> §2023:15.13.4 RV1 left truncation: 256 mod 2^8 = 0 → all-zero bits.
           MOVE FUNCTION BOOLEAN-OF-INTEGER(256, 8) TO BIT-8
           IF BIT-8 = B"00000000" DISPLAY "T6=OK"
              ELSE
              MOVE BIT-8 TO BIT-8-E
              DISPLAY "T6=" BIT-8-E END-IF
           STOP RUN.
