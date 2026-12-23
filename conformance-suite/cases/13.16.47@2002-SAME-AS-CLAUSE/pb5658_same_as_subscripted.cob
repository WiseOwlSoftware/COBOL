      *>--- conformance-case
      *> id: pb5658_same_as_subscripted
      *> rules: [2002-SR-13.16.47.2-1,
      *>     2002-SR-13.16.47.2-5,
      *>     2002-GR-13.16.47.3-1,
      *>     2002-SR-8.4.1.2.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - at COBOL-2002 SAME AS data-name-1 takes a
      *> subscript: its rule says only "Data-name-1 may be qualified."
      *>   cite.py: OK  §2002:13.16.47.2 SR1
      *> A data-name-n operand is a "User-defined word, including
      *> qualification and subscription if needed".
      *>   cite.py: OK  §2002:5.1.3
      *> A table element reference shall be subscripted, and each
      *> subscript is an integer literal (docs/conformance, D-CLAUSE-
      *> SUBSCRIPT).
      *>   cite.py: OK  §2002:8.4.1.2.2 SR5
      *> SR5 forbids an OCCURS clause in the description of data-name-1
      *> itself, so the subscripted target is an item subordinate to
      *> one.
      *>   cite.py: OK  §2002:13.16.47.2 SR5
      *> GR1: "as though the data description identified by data-name-1
      *> had been coded in place of the SAME AS clause", so C1 is PIC
      *> X(3) and D1 is PIC 9(2) VALUE 7.
      *>   cite.py: OK  §2002:13.16.47.3 GR1
      *> Fails if the subscripted operand is refused, or the copy loses
      *> its size or its VALUE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658S1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT.
          05 TE OCCURS 2.
             10 TA PIC X(3).
             10 TB PIC 9(2) VALUE 7.
       01 C1 SAME AS TA (2).
       01 D1 SAME AS TB OF TE (1).
       01 LEN PIC 9.
       01  D1-E PIC Z9.
       01  LEN-E PIC X.
       PROCEDURE DIVISION.
           MOVE D1 TO D1-E
           DISPLAY "[" D1-E "]"
           MOVE "ABCD" TO C1
           MOVE 123 TO D1
           MOVE FUNCTION LENGTH (C1) TO LEN
           MOVE D1 TO D1-E
           MOVE LEN TO LEN-E
           DISPLAY "[" C1 "] [" D1-E "] " LEN-E
           STOP RUN.
