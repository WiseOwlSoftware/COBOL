*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1260-odo-under-occurs-dynamic
*> rules: [SR-13.18.38.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1260 - ISO 13.18.38.3 SR1 b): the OCCURS clause "shall
      *>   not be specified in a data description entry that ... b) Has an
      *>   occurs-depending table subordinate to it". A Format 4 (DYNAMIC)
      *>   table is an OCCURS entry too: G below has an occurs-depending
      *>   table beneath it. (The same shape under a fixed OCCURS was
      *>   already COBOL0854; the dynamic arm compiled and aborted at
      *>   run time.)
      *> cite.py --check 13.18.38.3 "The OCCURS clause shall not be
      *>   specified in a data description entry that" -> OK
      *>   13.18.38.3 1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1260B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 R.
          05 G OCCURS DYNAMIC CAPACITY IN C FROM 2.
             10 T PIC X OCCURS 1 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1260_seven_nested_tables_are_legal
*> rules: [SR-13.18.38.3-10]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1260 - ISO 13.18.38.3 SR10: tables may nest "as long as the
      *>   number of subscripts required does not exceed seven" - so SEVEN
      *>   nested OCCURS entries are legal (the control for the eight-deep
      *>   negative pb1260-table-needs-eight-subscripts).
      *> cite.py --check 13.18.38.3 "as long as the number of subscripts
      *>   required does not exceed seven" -> OK  13.18.38.3 10)
      *> Derivation: the program compiles; MOVE "Z" TO the (1 2 1 2 1 2 1)
      *>   occurrence of the innermost table, and reading it back gives Z.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1260D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          02 A1 OCCURS 2.
           03 A2 OCCURS 2.
            04 A3 OCCURS 2.
             05 A4 OCCURS 2.
              06 A5 OCCURS 2.
               07 A6 OCCURS 2.
                08 A7 PIC X OCCURS 2.
       PROCEDURE DIVISION.
           MOVE "Z" TO A7 (1 2 1 2 1 2 1)
           DISPLAY "A7=" A7 (1 2 1 2 1 2 1)
           GOBACK.
END PROGRAM PB1260D.
*>--- test
*> id: pb1629-type-table-needs-eight-subscripts
*> rules: [SR-13.18.38.3-10]
*> portable: unverified
*>---
      *> kb/Work PB1629 - ISO 13.18.38.3 SR10: an OCCURS clause may be
      *>   subordinate to another "as long as the number of subscripts
      *>   required does not exceed seven"; the TYPE clause's effect is
      *>   "as though the data description identified by type-name-1 had
      *>   been coded in place" (13.18.57.4 GR1). TT holds ONE table, which
      *>   is legal in its declaration, and the subject G sits under seven
      *>   tables, so the copied table T is the EIGHTH dimension. The
      *>   composed entry is refused, at the entry that wrote the TYPE
      *>   clause. Control: pb1629_type_table_at_seven_subscripts_is_legal.
      *> cite.py --check 13.18.38.3 "as long as the number of subscripts
      *>   required does not exceed seven" -> OK  13.18.38.3 10)
      *> cite.py --check 13.18.57.4 "as though the data description
      *>   identified by type-name-1 had been coded in" -> OK  13.18.57.4 1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1629A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT TYPEDEF.
          02 T PIC X OCCURS 2.
       01 R.
          02 A1 OCCURS 2.
           03 A2 OCCURS 2.
            04 A3 OCCURS 2.
             05 A4 OCCURS 2.
              06 A5 OCCURS 2.
               07 A6 OCCURS 2.
                08 A7 OCCURS 2.
                 09 G TYPE TT.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1629_type_table_at_seven_subscripts_is_legal
*> rules: [SR-13.18.38.3-10]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1629 - ISO 13.18.38.3 SR10: tables may nest "as long as
      *>   the number of subscripts required does not exceed seven". The
      *>   subject G of the TYPE clause sits under SIX tables and TT holds
      *>   one, so the copied table T is the SEVENTH dimension - legal (the
      *>   control for pb1629-type-table-needs-eight-subscripts).
      *> cite.py --check 13.18.38.3 "as long as the number of subscripts
      *>   required does not exceed seven" -> OK  13.18.38.3 10)
      *> Derivation: the program compiles; MOVE "Z" TO the (1 2 1 2 1 2 1)
      *>   occurrence of T, and reading it back gives Z.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1629B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT TYPEDEF.
          02 T PIC X OCCURS 2.
       01 R.
          02 A1 OCCURS 2.
           03 A2 OCCURS 2.
            04 A3 OCCURS 2.
             05 A4 OCCURS 2.
              06 A5 OCCURS 2.
               07 A6 OCCURS 2.
                08 G TYPE TT.
       PROCEDURE DIVISION.
           MOVE "Z" TO T (1 2 1 2 1 2 1)
           DISPLAY "T=" T (1 2 1 2 1 2 1)
           GOBACK.
END PROGRAM PB1629B.
*>--- test
*> id: pb4463-odo-integer-1-not-less-than-integer-2
*> rules: [SR-13.18.38.3-16]
*> portable: unverified
*>---
      *> ISO §2023:13.18.38.3 SR16 (cite.py --check 13.18.38.3 "Integer-1 shall be greater than or equal to zero and
      *> integer-2 shall be greater than integer-1" -> OK 16)): the bounds of OCCURS integer-1 TO integer-2 DEPENDING ON
      *> are ordered. 5 TO 3 puts integer-1 above integer-2, so the clause is refused (COBOL0850, kb/Work PB4463).
      *> The rule has no introduction axis (OCCURS DEPENDING ON is COBOL-85), so it is refused at every edition.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4463OD.
DATA DIVISION.
WORKING-STORAGE SECTION.
77 N PIC 9 VALUE 3.
01 G.
   05 T PIC X OCCURS 5 TO 3 TIMES DEPENDING ON N.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: pb565-report-occurs-step-required
*> rules: [SR-13.18.38.3-16, SR-13.18.38.3-25]
*> portable: unverified
*>---
*> ⛔ AN ABSOLUTE COLUMN ON A REPEATING ENTRY REQUIRES THE STEP PHRASE (kb/Work PB565).
*> ISO/IEC 1989:2023 §2023:13.18.38.3 SR25: "The STEP phrase shall be specified if the entry: a) contains an
*> absolute LINE clause, or b) has an entry with an absolute LINE clause subordinate to it, or c) contains an
*> absolute COLUMN clause, or d) is subordinate to an entry with a LINE clause and has an entry with an
*> absolute COLUMN clause subordinate to it. In all other cases, the STEP phrase is optional."
*>
*> The rule has teeth: §2023:13.18.38.4 GR12 gives a STEP'd entry an interval, and its closing sentence gives an
*> unSTEP'd one "the vertical or horizontal interval … defined by the relative LINE or COLUMN numbers" — which
*> an ABSOLUTE COLUMN does not supply, so every repetition would land in the same column. This is the shape
*> the PB565 defect note's own repro carried, and it was not conforming source: an implementation that
*> accepted it would print one item where three were written, silently.
*>
*> Rejected at every edition that HAS the clause (it enters at 2002 — see pb565-report-occurs-at-85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB565STP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb565stp.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-ST.
       REPORT SECTION.
       RD  R-ST PAGE LIMIT IS 20 LINES.
       01  D-ST TYPE DE.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(3) OCCURS 3 TIMES VALUE "AAA".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-ST.
           GENERATE D-ST.
           TERMINATE R-ST.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb201_odo_count_carriers
*> rules: [SR-13.18.38.3-17]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB201, THE SECOND EMITTER. The same runtime method, the same bet
      *> on C# overload resolution, and the same CS1503 - but at a site that has
      *> no D18 route to fall back on, because it renders at CODEGEN time from a
      *> Place: RuntimeApi.TableOcc, the OCCURS DEPENDING ON current-count read
      *> that PlaceRenderer.SendingGroupImage slices a group's image to.
      *> ISO 13.18.38.3 rule 17 asks only that "Data-name-1 shall describe an
      *> integer", so a 20-digit COMP item and an unsigned BINARY-DOUBLE are both
      *> legal control items; 13.18.38.4 GR8a then sends "only that part of the
      *> table area that is specified by the value of the data item referenced by
      *> data-name-1". MEASURED on c347a0de - the DEFAULT strict lane, four
      *> errors on this exact program:
      *>   CS1503 Argument 1: cannot convert from 'System.Int128' to 'long'
      *>   CS1503 Argument 1: cannot convert from 'ulong' to 'long'
      *> Expected values: each control item is 2, so each group sends exactly its
      *> first two character positions, space-padded into the PIC X(5) receiver.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB201ODOCARRIERS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-WIDE PIC 9(20) USAGE COMP VALUE 2.
       01 N-ULNG USAGE BINARY-DOUBLE UNSIGNED.
       01 G1.
          05 T1 PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N-WIDE.
       01 G2.
          05 T2 PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N-ULNG.
       01 RA PIC X(5).
       01 RB PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 2 TO N-ULNG
           MOVE "AB" TO G1
           MOVE "CD" TO G2
           MOVE G1 TO RA
           MOVE G2 TO RB
           DISPLAY "A=[" RA "]"
           DISPLAY "B=[" RB "]"
           GOBACK.
END PROGRAM PB201ODOCARRIERS.
*>--- test
*> id: pb80_based_odo_group
*> rules: [SR-13.18.38.3-17, GR-13.18.38.4-8, GR-14.9.3.4-3, SR-14.9.39.3-19, RV-15.14.4-2, RV-15.50.4-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB80. ISO §2023:13.18.38.4 GR8: when a group containing an
      *> occurs-depending table is a sending or receiving operand and
      *> data-name-1 is OUTSIDE the group, "only that part of the table area
      *> that is specified by the value of the data item referenced by
      *> data-name-1 at the start of the operation will be used" (GR8a); the
      *> rule does not care how the group is stored. A BASED record
      *> (§2023:13.18.5) is a string-canonical class here, and its ODO group was
      *> never wrapped as an ODO operand: `MOVE BODO TO OUT` copied the MAXIMUM
      *> image (ABcccdddeee), a MOVE into it wrote past data-name-1's extent,
      *> and FUNCTION LENGTH(BODO) was a run-time stage. §2023:15.50.4 RV4a: LENGTH of
      *> "a based entry not associated with actual data" is the receiving-item
      *> (maximum) length — 2 + 5 × 3 = 17; r4b: an associated one is
      *> data-name-1's current extent — 2 + 2 × 3 = 8. The WORKING-STORAGE twin
      *> WODO is the control on every row.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB80BASEDODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NN PIC 9 VALUE 2.
       01 WODO.
          05 WF1 PIC X(2) VALUE "AB".
          05 WT OCCURS 1 TO 5 DEPENDING ON NN PIC X(3).
       01 BODO BASED.
          05 BF1 PIC X(2).
          05 BT OCCURS 1 TO 5 DEPENDING ON NN PIC X(3).
       01 OUT PIC X(20).
       01 L PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE L = FUNCTION LENGTH(BODO).
           DISPLAY "T0 LENGTH unassociated=" L.
           ALLOCATE BODO.
           MOVE "AB" TO BF1.
           MOVE "ccc" TO WT(1) BT(1).
           MOVE "ddd" TO WT(2) BT(2).
           MOVE "eee" TO WT(3) BT(3).
           MOVE ALL "-" TO OUT.
           MOVE WODO TO OUT.
           DISPLAY "T1 W sends [" OUT "]".
           MOVE ALL "-" TO OUT.
           MOVE BODO TO OUT.
           DISPLAY "T2 B sends [" OUT "]".
           COMPUTE L = FUNCTION LENGTH(BODO).
           DISPLAY "T3 LENGTH associated=" L.
           COMPUTE L = FUNCTION LENGTH(WODO).
           DISPLAY "T4 LENGTH W=" L.
           MOVE "XYZ12345678" TO BODO.
           DISPLAY "T5 B receives [" BF1 BT(1) BT(2) BT(3) "]".
           IF BODO = "XYZ12345" DISPLAY "T6 B compares its current part"
              ELSE DISPLAY "T6 WRONG" END-IF.
           DISPLAY "T7 B(2:4)=[" BODO(2:4) "]".
           MOVE 3 TO NN.
           MOVE ALL "-" TO OUT.
           MOVE BODO TO OUT.
           DISPLAY "T8 B sends 3 [" OUT "]".
           SET ADDRESS OF BODO TO NULL.
           COMPUTE L = FUNCTION LENGTH(BODO).
           DISPLAY "T9 LENGTH after SET NULL=" L.
           GOBACK.
END PROGRAM PB80BASEDODO.
*>--- test
*> id: pb1261-depending-not-global
*> rules: [SR-13.18.38.3-18]
*> portable: unverified
*>---
      *> kb/Work PB1261 - ISO 13.18.38.3 SR18: "If the OCCURS clause is specified in an entry
      *> subordinate to one containing the GLOBAL clause, data-name-1, if specified, shall be a global
      *> name". N is a local name, so a contained program could see T but not the count that sizes it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1261N18.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 G GLOBAL.
           05 T PIC X OCCURS 1 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
*>--- test
*> id: pb1261-report-depending-not-global
*> rules: [SR-13.18.38.3-18]
*> portable: unverified
*>---
      *> kb/Work PB1261 - ISO 13.18.38.3 SR18 is a FORMATS 2 AND 3 rule: a report group entry is
      *> subordinate to its RD, and RD RPT carries the GLOBAL clause (13.18.27.3 SR1 e)), so the
      *> DEPENDING object N shall be a global name; it is local. (The report OCCURS clause arrived
      *> in COBOL 2002.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1261NRD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "PB1261NRD.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       REPORT SECTION.
       RD RPT GLOBAL.
       01 TYPE DETAIL.
           02 LINE PLUS 1.
               03 COLUMN 1 PIC X VALUE "A" OCCURS 1 TO 3 DEPENDING ON N
                  STEP 2.
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
*>--- test
*> id: pb5797-depending-container-counter-global
*> rules: [SR-13.18.38.3-18]
*> portable: unverified
*>---
      *> kb/Work PB5797 - ISO 13.18.38.3 SR18: under a GLOBAL entry data-name-1 "shall be a global name and
      *> shall reference a data item that is described in the same data division". NG is global but is
      *> described in the CONTAINING program's data division, not the contained program's that holds T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5797OG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NG PIC 9 GLOBAL VALUE 2.
       PROCEDURE DIVISION.
       P1.
           CALL "PB5797IG"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5797IG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GLOBAL.
           05 T PIC X OCCURS 1 TO 5 TIMES DEPENDING ON NG.
       PROCEDURE DIVISION.
       Q1.
           EXIT PROGRAM.
       END PROGRAM PB5797IG.
       END PROGRAM PB5797OG.
*>--- test
*> id: pb5797-report-depending-container-counter
*> rules: [SR-13.18.38.3-18]
*> portable: unverified
*>---
      *> kb/Work PB5797 - ISO 13.18.38.3 SR18 (Formats 2 and 3): under the GLOBAL RD RPT of the contained
      *> program, the DEPENDING object NG shall be a global name "described in the same data division". NG
      *> is global but is described in the CONTAINING program's data division. (The report OCCURS clause
      *> arrived in COBOL 2002.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5797OR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NG PIC 9 GLOBAL VALUE 2.
       PROCEDURE DIVISION.
       P1.
           CALL "PB5797IR"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5797IR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "PB5797IR.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF REPORT IS RPT.
       REPORT SECTION.
       RD RPT GLOBAL.
       01 TYPE DETAIL.
           02 LINE PLUS 1.
               03 COLUMN 1 PIC X VALUE "A" OCCURS 1 TO 3 DEPENDING ON NG
                  STEP 2.
       PROCEDURE DIVISION.
       Q1.
           EXIT PROGRAM.
       END PROGRAM PB5797IR.
       END PROGRAM PB5797OR.
