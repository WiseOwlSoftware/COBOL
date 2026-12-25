      *>--- conformance-case
      *> id: renames_qualified_by_file_sort_file_and_record
      *> rules: [SR-13.18.45.3-3, 2014-SR-13.18.45.2-3,
      *>    2002-SR-13.16.43.2-3, SR-13.18.45.3-2,
      *>    2014-SR-13.18.45.2-2, 2002-SR-13.16.43.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.45.3 SR3: "Data-name-1 may be qualified only by the
      *> names of the associated level 01, FD, or SD entries."
      *> (§2014:13.18.45.2 SR3 is the same; §2002:13.16.43.2 SR3 has CD
      *> entries too, see g2-renames-qualified-by-record.)
      *> Three entries of level 66 have the name RX. Each is referenced
      *> by its level 01 name, and by the name of its FD or SD: RX alone
      *> would be ambiguous. RX is 5 characters in F1, 7 in S1 and 3 in
      *> WREC.
      *> Fails if one of the qualifiers is refused, or finds the RX of
      *> another record (another length).
      *> SR2: each entry of level 66 follows the last entry of its own
      *> record, not that of the last record of the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENQUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RENQUAL.DAT".
           SELECT S1 ASSIGN TO "RENQUAL.SRT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  FREC.
           05 FA PIC X(2).
           05 FB PIC X(3).
       66  RX RENAMES FA THRU FB.
       SD  S1.
       01  SREC.
           05 SA PIC X(4).
           05 SB PIC X(3).
       66  RX RENAMES SA THRU SB.
       WORKING-STORAGE SECTION.
       01  WREC.
           05 WA PIC X(3) VALUE "WWW".
       66  RX RENAMES WA.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY "WREC " RX OF WREC
           MOVE FUNCTION LENGTH(RX OF F1) TO N-E
           DISPLAY "F1  " N-E
           MOVE FUNCTION LENGTH(RX OF FREC) TO N-E
           DISPLAY "FREC" N-E
           MOVE FUNCTION LENGTH(RX OF S1) TO N-E
           DISPLAY "S1  " N-E
           MOVE FUNCTION LENGTH(RX OF SREC) TO N-E
           DISPLAY "SREC" N-E
           STOP RUN.
