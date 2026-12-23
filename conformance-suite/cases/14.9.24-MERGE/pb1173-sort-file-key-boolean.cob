*>--- conformance-case
*> id: pb1173-sort-file-key-boolean
*> rules: [SR-14.9.24.3-4, SR-14.9.40.3-6,
*>    2002-SR-14.8.36.2-6, 2014-SR-14.9.36.2-6]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB1173 — A FILE SORT KEY OF CLASS BOOLEAN IS REFUSED BY THE KEY-CLASS RULE.
      *>   cite.py --check 14.9.40.3 "Key data items shall not be of the class boolean, message-tag, object, or
      *>     pointer." -> OK §2023:14.9.40.3 SR6c
      *> KB is PIC 1 USAGE BIT, class boolean (USAGE BIT is a COBOL-2002 construct, so the rule can only fire from
      *> 2002). The statement used to compile clean.
      *> kb/Work PB2512 - the USING and GIVING records are sized to the SD record (its largest record, or its
      *> variable-length range), so the program breaks no rule of the record-size family (SORT SR5, SR11; MERGE
      *> SR3, SR12) and the key rule is the ONE reason it is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173FB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1173fb.tmp".
           SELECT IN1 ASSIGN TO "pb1173fbi.dat".
           SELECT OU1 ASSIGN TO "pb1173fbo.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC X.
          05 KB PIC 1 USAGE BIT.
       FD IN1.
       01 IR PIC X(2).
       FD OU1.
       01 OR1 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           SORT SW ASCENDING KEY KB USING IN1 GIVING OU1
           STOP RUN.
