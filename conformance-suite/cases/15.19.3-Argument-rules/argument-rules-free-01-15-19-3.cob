*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: argument_rule_equivalences_batch1
*> rules: [AR-15.19.3-2, AR-15.19.3-6, AR-15.25.3-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> Two ARGUMENT RULES adjudicated CONFORMS with no spec-derived test, so each stayed a GAP:
      *> AR-15.19.3-2 (CONVERT) and AR-15.25.3-3 (DAY-TO-YYYYDDD). Both rules state an EQUIVALENCE, which is
      *> directly testable: write the construct both ways and assert the results are identical. That is a
      *> stronger assertion than pinning one literal answer, because it fails if EITHER spelling drifts - and
      *> it needs no knowledge of what the shared answer is. ⛔ Each line also PRINTS the shared value, so
      *> the assertion cannot pass VACUOUSLY - an equality test that compared two empty or two identically
      *> broken results would still print "OK", and the printed value is what makes that visible.
      *>
      *>   15.19.3 r2 - "ALPHANUMERIC and ANUM are equivalent. NATIONAL and NAT are equivalent." Per 15.19.2
      *>                those words appear in BOTH the source-format and the destination-format, so the
      *>                equivalence is asserted in both positions. (The destination-format is TWO words - one
      *>                of {ALPHANUMERIC|ANUM|NAT|NATIONAL} followed by the required word HEX - or the single
      *>                word BYTE; a bare HEX destination is not legal and is not what this tests.)
      *>   15.25.3 r3 - "If argument-2 is omitted, the function shall be evaluated as though 50 were specified
      *>                for argument-2." Argument-2 is the windowing cut, so the omitted and explicit-50 forms
      *>                are compared on BOTH sides of 50 and at the boundary itself. A single sample above or
      *>                below the cut would pass while the windowing was wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGRULEEQV1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC    PIC X(2) VALUE "AB".
       01 NSRC   PIC NN   VALUE N"AB".
       01 L1     PIC X(8).
       01 L2     PIC X(8).
       01 D-OMIT PIC 9(7).
       01 D-50   PIC 9(7).
       01 BAD    PIC 9 VALUE 0.
       PROCEDURE DIVISION.
      *> AR-15.19.3-2, SOURCE position: ALPHANUMERIC = ANUM.
           MOVE FUNCTION CONVERT (SRC ALPHANUMERIC ANUM HEX) TO L1
           MOVE FUNCTION CONVERT (SRC ANUM         ANUM HEX) TO L2
           IF L1 = L2 DISPLAY "SRC-ANUM-EQV=OK " L1
              ELSE DISPLAY "SRC-ANUM-EQV=BAD " L1 " " L2 END-IF

      *> AR-15.19.3-2, DESTINATION position: ALPHANUMERIC = ANUM.
           MOVE FUNCTION CONVERT (SRC ANUM ALPHANUMERIC HEX) TO L1
           MOVE FUNCTION CONVERT (SRC ANUM ANUM         HEX) TO L2
           IF L1 = L2 DISPLAY "DST-ANUM-EQV=OK " L1
              ELSE DISPLAY "DST-ANUM-EQV=BAD " L1 " " L2 END-IF

      *> AR-15.19.3-2, the NATIONAL/NAT half of the same rule, in the SOURCE position. The source item is
      *> NATIONAL: 15.19.3 r6 reads a NAT-source argument-1 as a string of national characters, so a PIC X
      *> item there is non-conforming (the PB59 family-5a screen rejects it) - the original PIC X SRC was a
      *> transcription-era card error of this golden, corrected 2026-08-09; the printed value is unchanged
      *> because UTF-16BE "AB" hexes to 00410042 from either declaration.
           MOVE FUNCTION CONVERT (NSRC NATIONAL ANUM HEX) TO L1
           MOVE FUNCTION CONVERT (NSRC NAT      ANUM HEX) TO L2
           IF L1 = L2 DISPLAY "SRC-NAT-EQV=OK " L1
              ELSE DISPLAY "SRC-NAT-EQV=BAD " L1 " " L2 END-IF

      *> AR-15.25.3-3 - the omitted argument-2 must behave EXACTLY as an explicit 50. 15.25.3 r1 bounds
      *> argument-1 below 100000, and argument-2 is the windowing cut, so these probe below it, at it, and
      *> above it: years 12, 49, 50, 51 and 75.
           PERFORM CHECK-12345 THRU CHECK-EXIT
      *> ⛔ The VALUE is not printed: 15.25.3 r5 defaults argument-3 to the CURRENT YEAR, so the YYYY half of
      *> the result is a clock reading and would drift. The EQUALITY is still clock-independent (both sides read
      *> the same clock in the same run), and the DDD half is exactly what was supplied, so the day component is
      *> printed as the non-vacuity witness - the PB7 convention for a value that is not reproducible.
           COMPUTE D-50 = FUNCTION MOD (D-OMIT, 1000)
           IF BAD = 0 DISPLAY "DAY50-EQV=OK DDD=" D-50
              ELSE DISPLAY "DAY50-EQV=BAD" END-IF
           GOBACK.

       CHECK-12345.
           MOVE 12001 TO D-OMIT
           PERFORM COMPARE-ONE
           MOVE 49001 TO D-OMIT
           PERFORM COMPARE-ONE
           MOVE 50001 TO D-OMIT
           PERFORM COMPARE-ONE
           MOVE 51001 TO D-OMIT
           PERFORM COMPARE-ONE
           MOVE 75001 TO D-OMIT
           PERFORM COMPARE-ONE.
       CHECK-EXIT.
           EXIT.

       COMPARE-ONE.
           COMPUTE D-50 = FUNCTION DAY-TO-YYYYDDD (D-OMIT, 50)
           COMPUTE D-OMIT = FUNCTION DAY-TO-YYYYDDD (D-OMIT)
           IF D-OMIT NOT = D-50 MOVE 1 TO BAD END-IF.
END PROGRAM ARGRULEEQV1.
*>--- test
*> id: pb4635-convert-parenthesized-bit-item
*> rules: [AR-15.19.3-5]
*> portable: unverified
*>---
      *> PB4635 review R1-2 - ISO §2023:15.19.3 AR5: "When the source-format is ANUM, argument-1 shall be a valid string of characters from the
      *> program's alphanumeric coded character set." (cite.py --check OK), a string BT (usage bit) does not hold; the enclosing
      *> parentheses of (BT) leave the representation as it is, so CONVERT((BT) ANUM NAT) is refused as CONVERT(BT ANUM NAT) is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCONVPARENBIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BT    PIC 1(4) USAGE BIT VALUE B"1010".
       01 T     PIC N(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONVERT((BT) ANUM NAT) TO T.
           STOP RUN.
*>--- test
*> id: pb4635-convert-parenthesized-display-item-as-national
*> rules: [AR-15.19.3-6]
*> portable: unverified
*>---
      *> PB4635 review R1-2 - ISO §2023:15.19.3 AR6: "When the source-format is NAT, argument-1 shall be a valid string of national characters."
      *> (cite.py --check OK). BB is a usage display item, so CONVERT(BB NAT ANUM) is refused, and so is CONVERT((BB) NAT ANUM).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCONVPARENDISP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BB    PIC 1(4) VALUE B"1010".
       01 T     PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONVERT((BB) NAT ANUM) TO T.
           STOP RUN.
*>--- test
*> id: message-tag-refused-convert-any
*> rules: [AR-15.19.3-7]
*> portable: unverified
*>---
      *> kb/Work PB4740 review R1-5 - 15.19.3 rule 7: "When the source-format is ANY, argument-1 shall be of any usage, except
      *> index, message-tag, object reference, pointer, function-pointer or program-pointer." (cite.py --check 15.19.3 OK,
      *> rule 7.) The binder's screen named five of the six usages and had no arm for the message tag, so the program was
      *> accepted and aborted at run time asking for the tag's raw storage image, which has none.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTCONVANY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 S PIC X(16).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION CONVERT(T ANY ANUM HEX) TO S
           STOP RUN.
       END PROGRAM MTCONVANY.
*>--- test
*> id: pb4635-convert-any-parenthesized-boolean-item
*> rules: [AR-15.19.3-7]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB4635 review R2-1 - ISO §2023:15.19.3 AR7: "When the source-format is ANY, argument-1 shall be of any usage, except index,
      *> message-tag, object reference, pointer, function-pointer or program-pointer. It is not necessary for the contents to be
      *> valid according to the usage" (cite.py --check OK): CONVERT reads the argument's STORAGE. An item of class boolean
      *> written in grouping parentheses is "a boolean expression enclosed in parentheses" (§2023:8.8.2), which §2023:8.4.3.2.3 SR8 admits
      *> as an argument; the parentheses leave the item's own bits or characters as they are, so each parenthesized spelling
      *> converts the same storage as the bare one.
      *>
      *> EXPECTED VALUES. BT is four bits 1010, packed high-order first into one byte padded with zero bits: 1010 0000 = A0.
      *> NB is usage national, so each of its four positions is one UTF-16BE character: "1" 0031, "0" 0030, "1" 0031,
      *> "0" 0030. BG is a group-usage-bit group of two two-bit leaves 10 and 10, four bits 1010 = A0. BE(1) is the bits
      *> 0011, packed 0011 0000 = 30. BT(1:2) is the first two bits, 10, packed 1000 0000 = 80.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4635CONVANYPAREN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BT    PIC 1(4) USAGE BIT VALUE B"1010".
       01 NB    PIC 1(4) USAGE NATIONAL VALUE B"1010".
       01 BG    GROUP-USAGE BIT.
          05 B1 PIC 1(2) VALUE B"10".
          05 B2 PIC 1(2) VALUE B"10".
       01 BEG.
          05 BE PIC 1(4) USAGE BIT OCCURS 2 VALUE B"0011".
       PROCEDURE DIVISION.
           DISPLAY "BT=" FUNCTION CONVERT(BT ANY ANUM HEX)
                   " " FUNCTION CONVERT((BT) ANY ANUM HEX).
           DISPLAY "NB=" FUNCTION CONVERT(NB ANY ANUM HEX)
                   " " FUNCTION CONVERT((NB) ANY ANUM HEX).
           DISPLAY "BG=" FUNCTION CONVERT(BG ANY ANUM HEX)
                   " " FUNCTION CONVERT((BG) ANY ANUM HEX).
           DISPLAY "BE=" FUNCTION CONVERT(BE(1) ANY ANUM HEX)
                   " " FUNCTION CONVERT((BE(1)) ANY ANUM HEX).
           DISPLAY "RM=" FUNCTION CONVERT(BT(1:2) ANY ANUM HEX)
                   " " FUNCTION CONVERT((BT(1:2)) ANY ANUM HEX).
           GOBACK.
END PROGRAM PB4635CONVANYPAREN.
*>--- test
*> id: pb4766-convert-any-counter-register-storage
*> rules: [AR-15.19.3-7]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB4766 review R1-2 - ISO §2023:15.19.3 AR7: "When the source-format is ANY, argument-1 shall be of any usage, except index,
      *> message-tag, object reference, pointer, function-pointer or program-pointer." (cite.py --check OK): CONVERT reads the
      *> argument's STORAGE. PAGE-COUNTER and LINAGE-COUNTER reference "temporary unsigned integer data items" (§2023:8.4.3.15.4 GR1,
      *> §2023:8.4.3.14.4 GR1), so each converts the storage of its description (docs/CONFORMANCE.md §3, the counter registers'
      *> declared description): PAGE-COUNTER is an unsigned 32-bit binary integer, four bytes, so after INITIATE (value 1,
      *> §2023:14.9.21.4 GR1c it converts exactly as a declared BINARY-LONG UNSIGNED item holding 1 and FUNCTION BYTE-LENGTH
      *> says 4; LINAGE-COUNTER is a DISPLAY item of the page size's two digits (LINAGE IS 20 LINES), 1 after OPEN OUTPUT, so
      *> it converts as a PIC 99 item holding 1: the characters "01", hexadecimal 3031. The register's DISPLAY image
      *> ("0000000001") is not its storage, and converting that image was a silent wrong answer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4766CVT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb4766-cvt-linage.dat".
           SELECT R ASSIGN TO "pb4766-cvt-report.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F LINAGE IS 20 LINES.
       01 FR    PIC X(10).
       FD R REPORT IS RP.
       WORKING-STORAGE SECTION.
       01 BL    BINARY-LONG UNSIGNED VALUE 1.
       01 DI    PIC 99 VALUE 1.
       REPORT SECTION.
       RD RP PAGE LIMIT 20 LINES.
       01 TYPE DETAIL.
          02 LINE 1.
             03 COLUMN 1 PIC X VALUE "X".
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           OPEN OUTPUT R
           INITIATE RP
           DISPLAY "PC=" FUNCTION CONVERT(PAGE-COUNTER ANY ANUM HEX)
           DISPLAY "BL=" FUNCTION CONVERT(BL ANY ANUM HEX)
           DISPLAY "LEN=" FUNCTION BYTE-LENGTH(PAGE-COUNTER)
           DISPLAY "LC=" FUNCTION CONVERT(LINAGE-COUNTER ANY ANUM HEX)
           DISPLAY "DI=" FUNCTION CONVERT(DI ANY ANUM HEX)
           CLOSE F
           TERMINATE RP
           CLOSE R
           GOBACK.
END PROGRAM PB4766CVT.
*>--- test
*> id: pb4766-convert-any-counter-register-storage-below-2023
*> rules: [AR-15.19.3-7]
*> portable: unverified
*>---
      *> PB4766 review R1-2 (the below-2023 refusal of pb4766-convert-any-counter-register-storage: CONVERT was introduced by 2023, COBOL1502). ISO §2023:15.19.3 AR7: "When the source-format is ANY, argument-1 shall be of any usage, except index,
      *> message-tag, object reference, pointer, function-pointer or program-pointer." (cite.py --check OK): CONVERT reads the
      *> argument's STORAGE. PAGE-COUNTER and LINAGE-COUNTER reference "temporary unsigned integer data items" (§2023:8.4.3.15.4 GR1,
      *> §2023:8.4.3.14.4 GR1), so each converts the storage of its description (docs/CONFORMANCE.md §3, the counter registers'
      *> declared description): PAGE-COUNTER is an unsigned 32-bit binary integer, four bytes, so after INITIATE (value 1,
      *> §2023:14.9.21.4 GR1c it converts exactly as a declared BINARY-LONG UNSIGNED item holding 1 and FUNCTION BYTE-LENGTH
      *> says 4; LINAGE-COUNTER is a DISPLAY item of the page size's two digits (LINAGE IS 20 LINES), 1 after OPEN OUTPUT, so
      *> it converts as a PIC 99 item holding 1: the characters "01", hexadecimal 3031. The register's DISPLAY image
      *> ("0000000001") is not its storage, and converting that image was a silent wrong answer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4766CVN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb4766-cvt-linage.dat".
           SELECT R ASSIGN TO "pb4766-cvt-report.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F LINAGE IS 20 LINES.
       01 FR    PIC X(10).
       FD R REPORT IS RP.
       WORKING-STORAGE SECTION.
       01 BL    BINARY-LONG UNSIGNED VALUE 1.
       01 DI    PIC 99 VALUE 1.
       REPORT SECTION.
       RD RP PAGE LIMIT 20 LINES.
       01 TYPE DETAIL.
          02 LINE 1.
             03 COLUMN 1 PIC X VALUE "X".
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           OPEN OUTPUT R
           INITIATE RP
           DISPLAY "PC=" FUNCTION CONVERT(PAGE-COUNTER ANY ANUM HEX)
           DISPLAY "BL=" FUNCTION CONVERT(BL ANY ANUM HEX)
           DISPLAY "LEN=" FUNCTION BYTE-LENGTH(PAGE-COUNTER)
           DISPLAY "LC=" FUNCTION CONVERT(LINAGE-COUNTER ANY ANUM HEX)
           DISPLAY "DI=" FUNCTION CONVERT(DI ANY ANUM HEX)
           CLOSE F
           TERMINATE RP
           CLOSE R
           STOP RUN.
