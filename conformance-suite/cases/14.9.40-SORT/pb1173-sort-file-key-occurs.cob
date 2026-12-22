*>--- conformance-case
*> id: pb1173-sort-file-key-occurs
*> rules: [SR-14.9.40.3-6,
*>    2002-SR-14.8.36.2-6, 2014-SR-14.9.36.2-6]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB1173 — A FILE SORT KEY UNDER OCCURS IS REFUSED BY SR6 b) AND f), NOT BY THE SUBSCRIPT RULE.
      *>   cite.py --check 14.9.40.3 "Key data names shall not be subject to any OCCURS clauses" -> OK §2023:14.9.40.3 SR6b
      *>   cite.py --check 14.9.40.3 "None of the data items identified by key data-names may be described by an
      *>     entry that either contains an OCCURS clause or is subordinate to an entry that contains an OCCURS
      *>     clause." -> OK §2023:14.9.40.3 SR6f
      *> KOCC is a table; writing it unsubscripted used to draw COBOL2270 ("a table element needs a subscript"),
      *> true and beside the point: no subscript would make it a legal key. The key-admissibility predicate names the
      *> rule the statement breaks, for the key whether or not it is subscripted.
      *> kb/Work PB2512 - the USING and GIVING records are sized to the SD record (its largest record, or its
      *> variable-length range), so the program breaks no rule of the record-size family (SORT SR5, SR11; MERGE
      *> SR3, SR12) and the key rule is the ONE reason it is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173FC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1173fc.tmp".
           SELECT IN1 ASSIGN TO "pb1173fci.dat".
           SELECT OU1 ASSIGN TO "pb1173fco.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC X.
          05 KOCC PIC X OCCURS 2.
       FD IN1.
       01 IR PIC X(3).
       FD OU1.
       01 OR1 PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           SORT SW ASCENDING KEY KOCC USING IN1 GIVING OU1
           STOP RUN.
