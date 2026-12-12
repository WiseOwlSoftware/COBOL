*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: dyn_implicit_grow
*> rules: [GR-8.5.1.9.1-1]
*> accept: [2014]
*> portable: unverified
*>---
      *> OCCURS DYNAMIC implicit growth (increment 3, data-model D9; ISO 8.5.1.9.2/.9.3). A RECEIVING subscript past
      *> the current capacity GROWS the table to it, seeding the skipped intermediate occurrences (INITIALIZED); the
      *> CAPACITY register tracks the growth. A SENDING subscript out of range continues benignly (checking off, the
      *> COBOL-85 default) with a fresh default element -- never a growth, never a crash. FROM 2: MOVE 42 TO ELT(5)
      *> grows to 5 (occ 3-4 seeded 0); ELT(9) read (sending, > capacity) is benign 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYN-IMPLICIT-GROW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED PIC ZZ9.
       01 WS-TABLE.
          05 WS-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO 10.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 42 TO WS-E (5).
           MOVE WS-CAP TO ED.
           DISPLAY "CAP=[" ED "]".
           DISPLAY "E5=" WS-E (5).
           DISPLAY "E3=" WS-E (3).
           DISPLAY "E9=" WS-E (9).
           GOBACK.
END PROGRAM DYN-IMPLICIT-GROW.
*>--- test
*> id: dyn_nested_group_move
*> rules: [GR-8.5.1.9.1-1]
*> accept: [2014]
*> portable: unverified
*>---
      *> OCCURS DYNAMIC review #1 regression (data-model D9; ISO 8.5.1.9.3): a whole-GROUP receiving MOVE into a group
      *> nested BELOW the dynamic level must grow the table through the RECEIVING accessor (RefReceiving), NOT the
      *> sending one (RefSending drops an out-of-capacity write into benign scratch = silent data loss). FROM 2:
      *> MOVE to G(5) grows ELEM to 5 and the value lands. B holds the two SPACES the group MOVE leaves in it
      *> (14.9.25.4 GR4, "without consideration for the individual elementary or group items"), as it does in a
      *> fixed table; it read back 00 while a dynamic element's numeric member had a native carrier (kb/Work PB1939).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYN-NESTED-GROUP-MOVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED PIC ZZ9.
       01 T.
          05 ELEM OCCURS DYNAMIC CAPACITY IN CAP FROM 2.
             10 G.
                15 A PIC X(3).
                15 B PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB7" TO G (5).
           MOVE CAP TO ED.
           DISPLAY "CAP=[" ED "]".
           DISPLAY "A5=[" A OF G (5) "]".
           DISPLAY "B5=[" B OF G (5) "]".
           GOBACK.
END PROGRAM DYN-NESTED-GROUP-MOVE.
*>--- test
*> id: pb1411_dyn_vargroup_element_receiver
*> rules: [GR-8.5.1.9.1-1]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1411 - "its occurrences are created dynamically" (ISO 8.5.1.9.1 1)) holds when the
      *> receiving operand is an element of a dynamic-capacity table that is itself a VARIABLE-LENGTH GROUP
      *> (it holds a nested dynamic-capacity table). 8.5.1.9.3: "When a data item in a dynamic-capacity table
      *> is referenced as a receiving item and the value of the subscript exceeds the current capacity of the
      *> table, a new element is automatically created and the capacity of the table is increased to the
      *> value given by the subscript." MOVE SRC TO EL (3) therefore takes EL from capacity 1 to 3, and the
      *> variable-length group MOVE (14.9.25.4 GR9 / 14.6.9.2) lands in the new element: EA(3) = "ZZ", its
      *> nested table recreated as a copy of SB (B01, B02). The same holds for an element that is a BIT or
      *> NATIONAL group receiving as an elementary item (13.18.29.4 GR1b/GR2b): BG (2) and NG (3) are created
      *> and distributed (B1 = 10, B2 = 11; N1 = XY).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1411-DYN-VARGROUP-ELEMENT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC.
          05 SA PIC X(2) VALUE "ZZ".
          05 SB PIC X(3) OCCURS DYNAMIC CAPACITY IN SBC FROM 2.
       01 T.
          05 EL OCCURS DYNAMIC CAPACITY IN ELC FROM 1.
             10 EA PIC X(2).
             10 EB PIC X(3) OCCURS DYNAMIC CAPACITY IN EBC FROM 1.
       01 TB.
          05 BG OCCURS DYNAMIC CAPACITY IN BC GROUP-USAGE BIT.
             10 B1 PIC 1(2).
             10 B2 PIC 1(2).
       01 TN.
          05 NG OCCURS DYNAMIC CAPACITY IN NC GROUP-USAGE NATIONAL.
             10 N1 PIC N(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "B01" TO SB (1).
           MOVE "B02" TO SB (2).
           MOVE SRC TO EL (3).
           DISPLAY "ELC=" ELC.
           DISPLAY "EA3=[" EA (3) "] EB31=[" EB (3, 1) "] EB32=[" EB (3, 2) "]".
           MOVE B"1011" TO BG (2).
           DISPLAY "BC=" BC " B1=" B1 (2) " B2=" B2 (2).
           MOVE N"XY" TO NG (3).
           DISPLAY "NC=" NC " N1=" N1 (3).
           GOBACK.
END PROGRAM PB1411-DYN-VARGROUP-ELEMENT.
*>--- test
*> id: pb1042-external-dynamic-table
*> rules: [SR-8.5.1.9.1-3]
*> portable: unverified
*>---
      *> kb/Work PB1042 — a dynamic-capacity table in an EXTERNAL record is legal from COBOL 2014,
      *> the edition that introduced OCCURS DYNAMIC (ISO/IEC 1989:2023 §2023:8.5.1.9.1 SR3); below it the
      *> Format 4 OCCURS clause does not exist and the entry is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1042NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PB1042NR EXTERNAL.
          05 T PIC X(2) OCCURS DYNAMIC CAPACITY IN TC.
       PROCEDURE DIVISION.
           MOVE "AB" TO T(1)
           DISPLAY TC
           STOP RUN.
*>--- test
*> id: pb1042_external_dynamic_table
*> rules: [SR-8.5.1.9.1-3]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1042 — a dynamic-capacity table in an EXTERNAL record, shared by two programs.
      *> ISO/IEC 1989:2023 §2023:8.5.1.9.1 SR3: a dynamic-capacity table "may be defined in any place,
      *> other than the file section, in which a fixed-capacity table may be defined", and an
      *> EXTERNAL record of the working-storage section is such a place. §2023:13.18.22.4 GR1: every
      *> program describing PB1042XR references the ONE run-unit record, so the occurrences one
      *> program creates (§2023:8.5.1.9.3, a receiving subscript past the current capacity) exist in
      *> the other. A group MOVE recreates the receiving table (§2023:14.6.9.2); INITIALIZE leaves the
      *> capacity unchanged (§2023:14.9.20.4 GR10); SEARCH bounds at the current capacity.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1042XA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PB1042XR EXTERNAL.
          05 XH PIC X(3).
          05 T OCCURS DYNAMIC CAPACITY IN XC FROM 1 TO 5
               INDEXED BY TX.
             10 TA PIC X(2).
             10 TN PIC 9(3).
          05 XZ PIC X(2).
       01 YR.
          05 YH PIC X(3).
          05 Y OCCURS DYNAMIC CAPACITY IN YC FROM 1 TO 5.
             10 YA PIC X(2).
             10 YN PIC 9(3).
          05 YZ PIC X(2).
       01 N PIC 9(4).
       PROCEDURE DIVISION.
           MOVE "HHH" TO XH
           MOVE "ZZ" TO XZ
           MOVE "AA" TO TA(1)
           MOVE 11 TO TN(1)
           MOVE "BB" TO TA(2)
           MOVE 22 TO TN(2)
           DISPLAY "A1 " XC " [" PB1042XR "]"
           CALL "PB1042XB"
           DISPLAY "A2 " XC " [" PB1042XR "]"
           MOVE PB1042XR TO YR
           DISPLAY "A3 " YC " [" YR "]"
           MOVE FUNCTION LENGTH(PB1042XR) TO N
           DISPLAY "A4 " N " " FUNCTION SUM(TN(ALL))
           SET TX TO 1
           SEARCH T
              AT END DISPLAY "A5 NOT FOUND"
              WHEN TA(TX) = "DD" DISPLAY "A5 FOUND " TN(TX)
           END-SEARCH
           SET XC TO 1
           DISPLAY "A6 " XC " [" PB1042XR "]"
           MOVE "QQQ" TO YH
           SET YC TO 3
           MOVE "KK" TO YA(3)
           MOVE 777 TO YN(3)
           MOVE YR TO PB1042XR
           DISPLAY "A7 " XC " [" PB1042XR "] " TA(2) TN(3)
           INITIALIZE PB1042XR
           DISPLAY "A8 " XC " [" PB1042XR "]"
           GOBACK.
       END PROGRAM PB1042XA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1042XB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PB1042XR EXTERNAL.
          05 XH PIC X(3).
          05 T OCCURS DYNAMIC CAPACITY IN XC FROM 1 TO 5.
             10 TA PIC X(2).
             10 TN PIC 9(3).
          05 XZ PIC X(2).
       PROCEDURE DIVISION.
           DISPLAY "B1 " XC " " TA(2) " " TN(2)
           MOVE "DD" TO TA(4)
           MOVE 44 TO TN(4)
           GOBACK.
       END PROGRAM PB1042XB.
*>--- test
*> id: pb1629-same-as-dynamic-table-in-file-section
*> rules: [SR-8.5.1.9.1-3]
*> portable: unverified
*>---
      *> kb/Work PB1629 - ISO 8.5.1.9.1 item 3: a dynamic-capacity table
      *>   "may be defined in any place, other than the file section".
      *>   The SAME AS clause's effect is "as though the data description
      *>   identified by data-name-1 had been coded in place of the SAME AS
      *>   clause" (13.18.49.4 GR1), so the table of WS-SRC reaches the
      *>   group G of the file record FREC. The refusal is reported at G,
      *>   the entry that wrote the SAME AS clause (the unit test
      *>   ReferenceSitePositionTests pins the line), not at WS-SRC.
      *> cite.py --check 8.5.1.9.1 "it may be defined in any place, other
      *>   than the file section" -> OK  8.5.1.9.1 3)
      *> cite.py --check 13.18.49.4 "as though the data description
      *>   identified by data-name-1 had been coded in place" -> OK
      *>   13.18.49.4 1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1629D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1629d.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FREC.
          05 A PIC X(2).
          05 G SAME AS WS-SRC.
       WORKING-STORAGE SECTION.
       01 WS-SRC.
          05 T OCCURS DYNAMIC FROM 2 TO 5.
             10 E PIC X(3).
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1629-type-dynamic-table-in-file-section
*> rules: [SR-8.5.1.9.1-3]
*> portable: unverified
*>---
      *> kb/Work PB1629 - ISO 8.5.1.9.1 item 3: a dynamic-capacity table
      *>   "may be defined in any place, other than the file section".
      *>   The TYPE clause's effect is "as though the data description
      *>   identified by type-name-1 had been coded in place"
      *>   (13.18.57.4 GR1), so the table TT brings into the record FREC is
      *>   in the file section though the type declaration, in
      *>   working-storage, is legal. The refusal is reported at the
      *>   record entry FREC that wrote the TYPE clause (the unit test
      *>   ReferenceSitePositionTests pins the line), not at the
      *>   declaration.
      *> cite.py --check 8.5.1.9.1 "it may be defined in any place, other
      *>   than the file section" -> OK  8.5.1.9.1 3)
      *> cite.py --check 13.18.57.4 "as though the data description
      *>   identified by type-name-1 had been coded in" -> OK  13.18.57.4 1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1629C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1629c.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FREC TYPE TT.
       WORKING-STORAGE SECTION.
       01 TT TYPEDEF.
          05 T OCCURS DYNAMIC FROM 2 TO 5.
             10 E PIC X(3).
       PROCEDURE DIVISION.
           STOP RUN.
