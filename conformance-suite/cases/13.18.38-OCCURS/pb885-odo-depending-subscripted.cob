*>--- conformance-case
*> id: pb885-odo-depending-subscripted
*> rules: [SR-13.18.38.3-2, 2014-SR-13.18.38.2-2]
*> source-format: free
*> portable: unverified
*>---
      *> AN OCCURS ... DEPENDING ON OPERAND SHALL NOT BE SUBSCRIPTED (kb/Work PB885, the data-division arm).
      *> ISO/IEC 1989:2023 §2023:13.18.38.3 SR2 (all formats): "Data-name-1 and data-name-2 shall not be
      *> subscripted." The capture used to glue the reference into the name WS-TE(2) and report it "not
      *> defined"; it is now the ONE data-name-n screen, which names the subscript (COBOL2024).
      *> COBOL-2002 admits the subscript: data-name-1 "may be qualified" (§2002:13.16.36.2 SR2), and a data-name-n operand
      *> is a "User-defined word, including qualification and subscription if needed" (§2002:5.1.3). This program is
      *> refused at 85, 2014 and 2023; cases/13.16.36@2002-OCCURS-CLAUSE/pb5658_odo_subscripted is the 2002 witness.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB885ODS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-TE PIC 9 OCCURS 3 TIMES.
       01 T1.
          05 E1 PIC X OCCURS 1 TO 5 DEPENDING ON WS-TE (2).
       PROCEDURE DIVISION.
           DISPLAY T1
           STOP RUN.
