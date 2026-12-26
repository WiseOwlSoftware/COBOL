      *>--- conformance-case
      *> id: pb7992_varying_name_elsewhere_and_exception_3
      *> rules: [SR-13.18.64.3-2, SR-8.3.2.2-3, 2014-SR-13.18.64.2-2,
      *>    2002-SR-13.16.62.2-2]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.64.3 SR2 (§2002:13.16.62.2 SR2, §2014:13.18.64.2
      *> SR2): "Data-name-1 shall not be defined elsewhere in the source
      *> element, except as data-name-1 in another VARYING clause of an
      *> entry not subordinate to the subject of the current entry."
      *> P7992K's report counts with RI in two entries, neither
      *> subordinate to the other. RI is a paragraph-name of the contained
      *> program P7992L, another source element (§2023:10.5), so it breaks
      *> no rule here.
      *> FLD is a constant-name and the data-name of a printable item:
      *> §2023:8.3.2.2 exception 3 lets one word be both, and no reference
      *> to it is made but the constant's, as a length.
      *> DERIVATION. FLD prints RI for the occurrences 1 to 3 at columns 1,
      *> 4 and 7, and the second entry RI from 5 by 2 at columns 12 and 15.
      *> WHY IT CAN FAIL. A check that asks the container's words of the
      *> contained program, or that calls exception 3 a conflict, refuses
      *> the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7992K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "P7992K.TXT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT INP ASSIGN TO "P7992K.TXT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT
           RECORD CONTAINS 20 CHARACTERS
           REPORT IS RPX.
       FD  INP
           RECORD CONTAINS 20 CHARACTERS.
       01  INP-R PIC X(20).
       WORKING-STORAGE SECTION.
       01  FLD CONSTANT AS 1.
       01  W PIC X(FLD) VALUE "W".
       REPORT SECTION.
       RD  RPX.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  FLD COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 3
                   VARYING RI SOURCE RI.
               03  COLUMN 12 PIC 9 OCCURS 2 TIMES STEP 3
                   VARYING RI FROM 5 BY 2 SOURCE RI.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE RPX
           GENERATE DET
           TERMINATE RPX
           CLOSE PRT
           OPEN INPUT INP
           READ INP
               AT END DISPLAY "NO RECORD"
           END-READ
           DISPLAY "[" INP-R(1:15) "]"
           CLOSE INP
           DISPLAY W
           CALL "P7992L"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7992L.
       PROCEDURE DIVISION.
       MAIN-Q.
           PERFORM RI
           EXIT PROGRAM.
       RI.
           DISPLAY "RI OF P7992L".
       END PROGRAM P7992L.
       END PROGRAM P7992K.
