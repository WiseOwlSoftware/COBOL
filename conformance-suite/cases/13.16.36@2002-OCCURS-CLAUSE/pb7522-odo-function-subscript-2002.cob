      *>--- conformance-case
      *> id: pb7522-odo-function-subscript-2002
      *> rules: [2002-SR-13.16.36.2-2, 2002-GR-13.16.36.3-7, 2002-GR-13.16.36.3-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7522 - the clause's subscript is written as a
      *> function-identifier, FUNCTION MOD (V, 10), where the source
      *> test writes V. A subscript is an arithmetic expression
      *> (§2002:8.4.1.2.1), and an arithmetic expression may be an
      *> identifier referencing a numeric data item (§2002:8.8.1 p1),
      *> which a numeric function-identifier is. The subscript is
      *> evaluated where the clause identifies its operand, each time,
      *> as the data-name V was: V holds one digit, so MOD (V, 10) is V
      *> and every line below is the source test's.
      *> cite.py: OK  §2002:8.4.1.2.1, §2002:8.8.1 p1
      *>
      *> kb/Work PB7522 - a COBOL-2002 OCCURS DEPENDING ON object takes a
      *> subscript of any form ("Data-name-1 and data-name-2 may be
      *> qualified", §2002:13.16.36.2 SR2; §2002:5.1.3), and the value
      *> of the object is the number of occurrences "At the time the
      *> subject of entry is referenced" (§2002:13.16.36.3 GR7): the
      *> subscript I is read at each reference to the table.
      *> Derived, CNT(1)=2, CNT(2)=4, element PIC X(3), the object
      *> outside the group (GR8a: the part used is the object's value
      *> at the start of the operation):
      *>   I=1: LENGTH 6; MOVE of 15 "*" fills 6 characters.
      *>   I=2: LENGTH 12; the MOVE fills 12.
      *>   I=1: LENGTH 6 again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNTS.
          05 CNT PIC 9 OCCURS 2.
       01 I PIC 9 VALUE 1.
       01 G.
          05 E PIC X(3) OCCURS 1 TO 5
              DEPENDING ON CNT (FUNCTION MOD (I, 10)).
       01 H.
          05 HX PIC X(15).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 2 TO CNT (1)
           MOVE 4 TO CNT (2)
           DISPLAY "LENGTH " FUNCTION LENGTH (G)
           MOVE ALL "*" TO HX
           MOVE H TO G
           DISPLAY "G [" G "]"
           MOVE 2 TO I
           DISPLAY "LENGTH " FUNCTION LENGTH (G)
           MOVE H TO G
           DISPLAY "G [" G "]"
           MOVE 1 TO I
           DISPLAY "LENGTH " FUNCTION LENGTH (G)
           STOP RUN.
