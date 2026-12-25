      *>--- conformance-case
      *> id: g2-arg-index-pointer
      *> rules: [2002-AR-15.2-4, 2002-AR-15.2-12,
      *>    2014-RV-15.6-T22.49, 2014-RV-15.6-T22.53,
      *>    2014-RV-15.6-T22.60, 2014-RV-15.6-T22.61,
      *>    2014-SR-13.18.60.2-10, 2014-AR-15.3-12, 2014-AR-15.3-4,
      *>    2014-RV-15.55.3-1, 2002-RV-15.5-T22.42,
      *>    2002-RV-15.5-T22.46, 2002-RV-15.5-T22.53,
      *>    2002-RV-15.5-T22.54, 2002-SR-13.16.58.2-9,
      *>    SR-13.18.60.3-10, AR-15.3-5, AR-15.3-13, 2002-RV-15.47.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:15.2 AR4 - "An index data item shall be specified": index
      *> data items given to MAX, MIN, ORD-MAX, ORD-MIN, LENGTH and
      *> BYTE-LENGTH (Table 22 Ind1).
      *> §2002:15.2 AR12 - "A data item of class pointer shall be
      *> specified": a USAGE POINTER item given to LENGTH and
      *> BYTE-LENGTH (Table 22 Ptr1).
      *> The implementor chooses the value an index data item holds for
      *> an occurrence number (§2002:13.16.58.3 GR9), and index data
      *> items compare by those actual values (§2002:8.8.4.1.1.10), so
      *> the expectations rest only on what the text fixes:
      *>   IX1 3 OK  IX1 (occurrence 3) and IX2 (occurrence 5) differ,
      *>             and the relation IX1 > IX2 says which is the
      *>             greater. ORD-MAX and ORD-MIN name the two positions
      *>             and sum to 3 (§2002:15.58.3 RV1, 15.59.3 RV1); MAX
      *>             and MIN return the content of the argument they
      *>             name (§2002:15.47.3 RV1), and SET TX TO that content
      *>             then SET W-N TO TX gives its occurrence number.
      *>   IX2 1 1  3  IX1 given twice equals itself, so ORD-MAX and
      *>             ORD-MIN name the leftmost (15.58.3 RV3); MAX(IX3),
      *>             where IX3 was SET from IX1 (content placed
      *>             unchanged), is occurrence 3.
      *>   IX3 OK    LENGTH and BYTE-LENGTH of an index data item are
      *>             the size of a data item, so positive (15.39.3 RV3,
      *>             15.12.3 RV1); the size itself is the implementor's.
      *>   PT1 OK    the same for the pointer item P1.
      *> A refused argument, or a wrong ordinal, fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ARG03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TE PIC X OCCURS 9 INDEXED BY TX.
       01 IX1 USAGE INDEX.
       01 IX2 USAGE INDEX.
       01 IX3 USAGE INDEX.
       01 P1  USAGE POINTER.
       01 W-MX PIC 99.
       01 W-MN PIC 99.
       01 N1A  PIC 9.
       01 N1B  PIC 9.
       01 N1C  PIC 9.
       01 W-HI PIC 9.
       01 W-LO PIC 9.
       01 O-HI PIC 99.
       01 O-LO PIC 99.
       01 N1-X PIC X.
       01 N2-X PIC X.
       01 W-MX-E PIC Z9.
       PROCEDURE DIVISION.
       P0.
           SET TX TO 3
           SET IX1 TO TX
           SET TX TO 5
           SET IX2 TO TX
           SET IX3 TO IX1
           IF IX1 > IX2
               MOVE 1 TO W-HI
               MOVE 3 TO O-HI
               MOVE 2 TO W-LO
               MOVE 5 TO O-LO
           ELSE
               MOVE 2 TO W-HI
               MOVE 5 TO O-HI
               MOVE 1 TO W-LO
               MOVE 3 TO O-LO
           END-IF
           MOVE FUNCTION ORD-MAX(IX1 IX2) TO N1A
           MOVE FUNCTION ORD-MIN(IX1 IX2) TO N1B
           COMPUTE N1C = N1A + N1B
           SET TX TO FUNCTION MAX(IX1 IX2)
           SET W-MX TO TX
           SET TX TO FUNCTION MIN(IX1 IX2)
           SET W-MN TO TX
           IF N1A = W-HI AND W-MX = O-HI
              AND N1B = W-LO AND W-MN = O-LO
               MOVE N1C TO N1-X
              DISPLAY "IX1 " N1-X " OK"
           ELSE
               DISPLAY "IX1 BAD"
           END-IF
           MOVE FUNCTION ORD-MAX(IX1 IX1) TO N1A
           MOVE FUNCTION ORD-MIN(IX1 IX1) TO N1B
           SET TX TO FUNCTION MAX(IX3)
           SET W-MX TO TX
           MOVE N1A TO N1-X
           MOVE N1B TO N2-X
           MOVE W-MX TO W-MX-E
           DISPLAY "IX2 " N1-X " " N2-X " " W-MX-E
           IF FUNCTION LENGTH(IX1) > 0
              AND FUNCTION BYTE-LENGTH(IX1) > 0
               DISPLAY "IX3 OK"
           ELSE
               DISPLAY "IX3 BAD"
           END-IF
           IF FUNCTION LENGTH(P1) > 0
              AND FUNCTION BYTE-LENGTH(P1) > 0
               DISPLAY "PT1 OK"
           ELSE
               DISPLAY "PT1 BAD"
           END-IF
           STOP RUN.
