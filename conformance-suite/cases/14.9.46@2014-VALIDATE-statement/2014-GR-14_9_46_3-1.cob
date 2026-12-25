      *>--- conformance-case
      *> id: 2014-GR-14_9_46_3-1
      *> rules: [2014-GR-14.9.46.3-1, GR-14.9.50.4-1,
      *>    2002-GR-14.8.46.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:14.9.46.3 GR1 (VALIDATE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r23 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VGUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OUT-N  PIC N(2) VALUE N"..".
       01  OUT-B  PIC 1(2) VALUE B"00".
       01  OUT-BE PIC X(2).
       01  NREC GROUP-USAGE NATIONAL.
           05  N-NUM  PIC 9(2).
           05  N-TXT  PIC N(2).
               88  VALUE N"OK" VALID.
       01  BREC GROUP-USAGE BIT.
           05  B-A  PIC 1(2) DEFAULT B"11" DESTINATION IS OUT-B.
       01  ST-NUM PIC X VALIDATE-STATUS "F" WHEN ERROR ON FORMAT
                        FOR N-NUM.
       01  ST-TXT PIC X VALIDATE-STATUS "C" WHEN ERROR ON CONTENT
                        FOR N-TXT.
       PROCEDURE DIVISION.
       M1.
           MOVE N"1X" TO NREC (1:2)
           MOVE N"NO" TO N-TXT
           MOVE "-" TO ST-NUM ST-TXT
           VALIDATE NREC
           DISPLAY "[" ST-NUM "][" ST-TXT "]"
           MOVE B"10" TO B-A
           VALIDATE BREC
           MOVE OUT-B TO OUT-BE
           DISPLAY "B=" OUT-BE
           STOP RUN.
