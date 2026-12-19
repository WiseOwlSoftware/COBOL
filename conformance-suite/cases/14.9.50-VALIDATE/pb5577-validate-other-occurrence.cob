      *>--- conformance-case
      *> id: pb5577-validate-other-occurrence
      *> rules: [GR-14.9.50.4-9, GR-14.9.50.4-10]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.50.4 GR9 and GR10 (ISO/IEC 1989:2002 §14.8.46.3
      *> GR9, GR10) speak of "the data item referenced by identifier-1",
      *> the occurrence the operand's subscript names. VALIDATE ENT(2)
      *> distributes A to B OF ENT(1) and takes C's default from C OF
      *> ENT(1): neither lies in ENT(2), so the statement is legal
      *> (kb/Work PB5577 review R1-2). A DESTINATION whose subscript is a
      *> run-time quantity (Y OF E2(IX)) is not refused: it overlaps the
      *> operand only for some values, and here IX names the other one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577OO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OUT1          PIC 9 VALUE 0.
       01 TBL.
          05 ENT OCCURS 3.
             10 A       PIC 9 DESTINATION B OF ENT(1).
             10 B       PIC 9.
             10 C       PIC 9 DEFAULT C OF ENT(1) DESTINATION OUT1.
       01 IX            PIC 9 VALUE 1.
       01 T2.
          05 E2 OCCURS 2.
             10 X       PIC 9 DESTINATION Y OF E2(IX).
             10 Y       PIC 9.
       01  OUT1-E PIC X.
       PROCEDURE DIVISION.
           MOVE "123456789" TO TBL
           VALIDATE ENT(2)
           MOVE OUT1 TO OUT1-E
           DISPLAY TBL " " OUT1-E
           MOVE "78 " TO ENT(3)
           VALIDATE ENT(3)
           MOVE OUT1 TO OUT1-E
           DISPLAY TBL " " OUT1-E
           MOVE "1234" TO T2
           VALIDATE E2(2)
           DISPLAY T2
           STOP RUN.
