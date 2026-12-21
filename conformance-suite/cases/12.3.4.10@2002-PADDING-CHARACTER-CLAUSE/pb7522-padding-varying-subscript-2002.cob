      *>--- conformance-case
      *> id: pb7522-padding-varying-subscript-2002
      *> rules: [2002-SR-12.3.4.10.2-2, 2002-GR-12.3.4.10.3-3,
      *>     2002-SR-8.4.1.2.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7522 - at COBOL-2002 the PADDING CHARACTER
      *> data-name-1 may be a table element written with a data-name
      *> subscript. data-name-1 is a user-defined word "including
      *> qualification and subscription if needed", and the clause's
      *> rule says only "Data-name-1 may be qualified."
      *>   cite.py: OK  §2002:5.1.3, §2002:12.3.4.10.2 SR2
      *> The value of the data item referenced by data-name-1 "at the
      *> time the OPEN statement that creates the file is executed, is
      *> used as the value of the padding character" (§2002:12.3.4.10.3
      *> GR3), so PC (I) is the element I selects at that OPEN. Whether
      *> padding characters apply to the device is the implementor's
      *> (§2002:12.3.4.10.3 GR2), so the test is not portable; WiseOwl
      *> COBOL's devices take none (docs/conformance section 3.6).
      *>
      *> Derived. The record written is read back unchanged: ABCD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522PC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb7522-padding.dat"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS PC (I).
       DATA DIVISION.
       FILE SECTION.
       FD  SQF.
       01  SQ-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  PC-TAB.
           05  PC PIC X OCCURS 2 TIMES.
       01  I  PIC 9 VALUE 2.
       PROCEDURE DIVISION.
           MOVE "*" TO PC (1)
           MOVE "#" TO PC (2)
           OPEN OUTPUT SQF
           MOVE "ABCD" TO SQ-REC
           WRITE SQ-REC
           CLOSE SQF
           OPEN INPUT SQF
           READ SQF AT END DISPLAY "END" END-READ
           DISPLAY SQ-REC
           CLOSE SQF
           STOP RUN.
