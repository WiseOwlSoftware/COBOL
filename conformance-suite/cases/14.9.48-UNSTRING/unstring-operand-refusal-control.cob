      *>--- conformance-case
      *> id: unstring-operand-refusal-control
      *> rules: [SR-14.9.48.3-1, 2014-SR-14.9.44.2-1,
      *>     2002-SR-14.8.44.2-1, SR-14.9.48.3-2, 2014-SR-14.9.44.2-2,
      *>     2002-SR-14.8.44.2-2, SR-14.9.48.3-3, 2014-SR-14.9.44.2-3,
      *>     2002-SR-14.8.44.2-3, SR-14.9.48.3-4, 2014-SR-14.9.44.2-4,
      *>     2002-SR-14.8.44.2-4, SR-14.9.48.3-5, 2014-SR-14.9.44.2-5,
      *>     2002-SR-14.8.44.2-5, SR-14.9.48.3-6, 2014-SR-14.9.44.2-6,
      *>     2002-SR-14.8.44.2-6, SR-14.9.48.3-7, 2014-SR-14.9.44.2-7,
      *>     2002-SR-14.8.44.2-7]
      *> accept: {from: 2002}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> The legal twin of the refused UNSTRING operand forms of ISO
      *> 14.9.48.3 SR1 to SR7: each refused test is this program with
      *> one statement changed. S is split at its commas into AB and
      *> CD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4UNSOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(9) VALUE "AB,CD,EF ".
       01 N PIC 9(3) VALUE 123.
       01 D1 PIC X VALUE ",".
       01 D2 PIC X VALUE ";".
       01 NDL PIC 9 VALUE 5.
       01 AL PIC A(9) VALUE "ABCDEFGHI".
       01 ADL PIC A VALUE "B".
       01 ADI PIC A(2).
       01 DI PIC X(2).
       01 DIN PIC 9.
       01 NS PIC N(9) VALUE N"AB,CD,EF ".
       01 ND1 PIC N VALUE N",".
       01 ND2 PIC N VALUE N";".
       01 NDI PIC N(2).
       01 NA PIC N(4).
       01 NB PIC N(4).
       01 A PIC X(4).
       01 B PIC X(4).
       01 RAE PIC X/X.
       01 RNE PIC Z9.
       01 RBIN PIC 9(2) USAGE BINARY.
       01 RPS PIC 9P.
       01 RBO PIC 1(2).
       01 RNED PIC N/N.
       01 CNT PIC 99 VALUE 0.
       01 CNF PIC 9V9 VALUE 0.
       01 CNP PIC 9P VALUE 0.
       01 CNX PIC XX.
       01 TLY PIC 99 VALUE 0.
       01 PTR PIC 99 VALUE 1.
       01 PG.
          05 PG1 PIC 99 VALUE 1.
       01 PX PIC XX VALUE "01".
       01 PNI PIC 9V9 VALUE 1.
       01 PSM PIC 9 VALUE 1.
       01 PPS PIC 99P VALUE 10.
       PROCEDURE DIVISION.
       MAIN.
           UNSTRING S INTO A.
           UNSTRING S DELIMITED BY D1 OR D2 INTO A B.
           UNSTRING S DELIMITED BY "," OR ";" INTO A B.
           UNSTRING S DELIMITED BY ","
               INTO A DELIMITER IN DI COUNT IN CNT.
           UNSTRING S DELIMITED BY "," INTO A COUNT IN CNT.
           UNSTRING S DELIMITED BY "," INTO A B TALLYING IN TLY.
           UNSTRING S DELIMITED BY "," INTO A B WITH POINTER PTR.
           UNSTRING NS DELIMITED BY N","
               INTO NA DELIMITER IN NDI.
           UNSTRING NS DELIMITED BY ND1 OR ND2 INTO NA NB.
           UNSTRING S DELIMITED BY "," INTO A B.
           DISPLAY A "|" B.
           STOP RUN.
