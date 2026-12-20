      *>--- conformance-case
      *> id: pb5658_odo_subscripted
      *> rules: [2002-SR-13.16.36.2-2,
      *>     2002-SR-13.16.36.2-18,
      *>     2002-GR-13.16.36.3-7,
      *>     2002-GR-13.16.36.3-8,
      *>     2002-SR-8.4.1.2.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - at COBOL-2002 the OCCURS clause's DEPENDING ON
      *> data-name-1 takes a subscript: its rule says only "Data-name-1
      *> and data-name-2 may be qualified."
      *>   cite.py: OK  §2002:13.16.36.2 SR2
      *> A data-name-n operand is a "User-defined word, including
      *> qualification and subscription if needed".
      *>   cite.py: OK  §2002:5.1.3
      *> A table element reference shall be subscripted, and each
      *> subscript is an integer literal (docs/conformance, D-CLAUSE-
      *> SUBSCRIPT).
      *>   cite.py: OK  §2002:8.4.1.2.2 SR5
      *> "The value of the data item referenced by data-name-1
      *> represents the current number of occurrences of the subject of
      *> the entry."
      *>   cite.py: OK  §2002:13.16.36.3 GR7
      *> GR8a: the object outside the group, "only that part of the
      *> table area that is specified by the value of the data item
      *> referenced by data-name-1 at the start of the operation will be
      *> used"; GR8b: inside the group and the group sending, the same
      *> part.
      *>   cite.py: OK  §2002:13.16.36.3 GR8
      *> TBL depends on CNT (2) = 3, so "ABCDE" moved to it keeps ABC;
      *> at CNT (2) = 1 it is A. R2 depends on C (2) = 2 within the
      *> record and before the table (SR18), so R2 sends 1, 2, W and X.
      *> Fails if CNT (1) = 5 or C (1) = 1 is read as the count.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658O1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT-T.
          05 CNT PIC 9 OCCURS 2.
       01 TBL.
          05 E PIC X OCCURS 1 TO 5 DEPENDING ON CNT (2).
       01 R2.
          05 C PIC 9 OCCURS 2.
          05 T2 PIC X OCCURS 1 TO 4 DEPENDING ON C (2).
       01 W PIC X(6).
       01 LEN PIC 9.
       01  LEN-E PIC X.
       PROCEDURE DIVISION.
           MOVE 5 TO CNT (1) MOVE 3 TO CNT (2)
           MOVE "ABCDE" TO TBL
           MOVE TBL TO W
           MOVE FUNCTION LENGTH (TBL) TO LEN
           MOVE LEN TO LEN-E
           DISPLAY "[" W "] " LEN-E
           MOVE 1 TO CNT (2)
           MOVE TBL TO W
           DISPLAY "[" W "]"
           MOVE 1 TO C (1) MOVE 2 TO C (2)
           MOVE "W" TO T2 (1) MOVE "X" TO T2 (2)
           MOVE R2 TO W
           MOVE FUNCTION LENGTH (R2) TO LEN
           MOVE LEN TO LEN-E
           DISPLAY "[" W "] " LEN-E
           STOP RUN.
