*>--- conformance-case
*> id: pb1173-sort-file-key-dynamic-length
*> rules: [SR-14.9.24.3-4, SR-14.9.40.3-6, 2014-SR-14.9.36.2-6]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB1173 + PB1052 — A FILE SORT KEY THAT IS A DYNAMIC-LENGTH ITEM IS REFUSED BY SR6 d), NOT BY A CAPABILITY.
      *>   cite.py --check 14.9.40.3 "A key data item shall not be a variable-length group, an occurs-depending-on
      *>     data item, a dynamic-length elementary item or an item subordinate to a dynamic-capacity table."
      *>     -> OK §2023:14.9.40.3 SR6d
      *> SK is PIC X DYNAMIC LENGTH (a COBOL-2014 construct). The statement was refused all along, but as "key 'SK' has
      *> no character image" — a statement about the compiler — where the standard names the case.
      *> kb/Work PB2512 - the USING and GIVING records are sized to the SD record (its largest record, or its
      *> variable-length range), so the program breaks no rule of the record-size family (SORT SR5, SR11; MERGE
      *> SR3, SR12) and the key rule is the ONE reason it is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173FD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1173fd.tmp".
           SELECT IN1 ASSIGN TO "pb1173fdi.dat".
           SELECT OU1 ASSIGN TO "pb1173fdo.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC X.
          05 SK PIC X DYNAMIC LENGTH LIMIT 3.
       FD IN1.
       01 IR PIC X(4).
       FD OU1.
       01 OR1 PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           SORT SW ASCENDING KEY SK USING IN1 GIVING OU1
           STOP RUN.
