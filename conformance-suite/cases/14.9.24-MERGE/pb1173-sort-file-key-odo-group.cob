*>--- conformance-case
*> id: pb1173-sort-file-key-odo-group
*> rules: [SR-14.9.24.3-4, SR-14.9.40.3-6,
*>    2002-SR-14.8.36.2-6, 2014-SR-14.9.36.2-6]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB1173 — A FILE SORT KEY THAT IS A GROUP HOLDING AN OCCURS DEPENDING TABLE IS REFUSED.
      *>   cite.py --check 14.9.40.3 "A key data item shall not be a variable-length group, an occurs-depending-on
      *>     data item, a dynamic-length elementary item or an item subordinate to a dynamic-capacity table."
      *>     -> OK §2023:14.9.40.3 SR6d
      *>   cite.py --check 13.18.38.4 "is an occurs-depending group item" -> OK §2023:13.18.38.4 GR8
      *> KODO has an entry subordinate to it that specifies DEPENDING, so it is an occurs-depending group item and its
      *> length varies with CNT; SR6 e) takes "the same byte positions" as the key in every record, which no varying
      *> window can be. The statement used to compile clean.
      *> kb/Work PB2512 - the USING and GIVING records are sized to the SD record (its largest record, or its
      *> variable-length range), so the program breaks no rule of the record-size family (SORT SR5, SR11; MERGE
      *> SR3, SR12) and the key rule is the ONE reason it is refused.
      *> EVERY EDITION'S OWN TEXT FORBIDS THE KEY (docs/conformance/3/D-SKE.md, kb/Work PB5321), so it is refused at 85, 2002,
      *> 2014 and 2023: §1985:XI.4.4.3 SR4c "The data items identified by key data-names must not be group items that
      *> contain variable occurrence data items" (the --std 85 refusal quotes it) and §2002:14.8.36.2 SR6d "shall not be
      *> variable-length data items".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173FO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1173fo.tmp".
           SELECT IN1 ASSIGN TO "pb1173foi.dat".
           SELECT OU1 ASSIGN TO "pb1173foo.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 CNT PIC 9.
          05 KODO.
             10 KODE PIC X OCCURS 1 TO 3 DEPENDING ON CNT.
       FD IN1.
       01 IR PIC X(4).
       FD OU1.
       01 OR1 PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           SORT SW ASCENDING KEY KODO USING IN1 GIVING OU1
           STOP RUN.
