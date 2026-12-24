      *>--- conformance-case
      *> id: GR-14_6_2_3_2-p4
      *> rules: [GR-14.6.2.3.2-p4]
      *> accept: {from: 2023}
      *> requires: [A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.2.3.2. The national sequence. An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1 RECURSIVE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE
           FOR ALPHANUMERIC IS REV FOR NATIONAL IS NREV.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" THRU "A"
           ALPHABET NREV FOR NATIONAL IS N"Z" THRU N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9 VALUE 0.
       LOCAL-STORAGE SECTION.
       01 L PIC X(3) VALUE LOW-VALUE.
       01 NL PIC N(3) VALUE LOW-VALUE.
       01 DT.
          05 EL OCCURS DYNAMIC CAPACITY CAP FROM 2 INITIALIZED.
             10 EN PIC N VALUE LOW-VALUE.
       PROCEDURE DIVISION.
       M.
           ADD 1 TO D.
           DISPLAY "[" L "]" NL "|" EN(1) EN(2) "|".
           IF D = 1 CALL "N1".
           GOBACK.
       END PROGRAM N1.
