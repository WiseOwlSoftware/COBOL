      *>--- conformance-case
      *> id: pb5761_composed_out_of_line_records
      *> rules: [GR-13.18.33.4-3, GR-13.18.49.4-1, GR-13.18.57.4-1]
      *> accept: [2014]
      *> requires: [2014-A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5761, the composed arms of a shared record area.
      *> §2023:13.18.33.4 GR3: "Multiple level 1 entries subordinate
      *> to a FD or SD entry represent implicit redefinitions of the
      *> same area". RP is written SAME AS WP: "The effect of the SAME
      *> AS clause is as though the data description identified by
      *> data-name-1 had been coded in place" (§2023:13.18.49.4 GR1),
      *> so RP is a level-1 USAGE POINTER record. RV is written TYPE
      *> VT, "as though the data description identified by type-name-1
      *> had been coded in place" (§2023:13.18.57.4 GR1), so RV is a
      *> group holding a dynamic-length item. No rule bars either from
      *> the FD's area.
      *> Expected: a record written from R1 and read back is R1's
      *> content (§2023:14.9.30.4 GR13c: "the record is made available
      *> in the record area"); RP then holds the NULL a SET stores in
      *> it, and VN and VA the values MOVEd to them, VA all three
      *> characters of "XYZ" (a dynamic-length item takes the length
      *> of what is moved to it).
      *> Fails if the compiler refuses RP or RV (COBOL0899 before
      *> kb/Work PB5761, while the same records written in place
      *> compiled).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5761CO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5761co.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       01 RP SAME AS WP.
       01 RV TYPE VT.
       WORKING-STORAGE SECTION.
       01 WP USAGE POINTER.
       01 VT TYPEDEF.
          05 VN PIC 9.
          05 VA PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F1
           MOVE "ABCDEFGH" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY "R1=" R1
           SET RP TO NULL
           IF RP = NULL DISPLAY "RP NULL" ELSE DISPLAY "RP SET" END-IF
           MOVE 3 TO VN OF RV
           MOVE "XYZ" TO VA OF RV
           DISPLAY "VN=" VN OF RV " VA=" VA OF RV
           CLOSE F1
           STOP RUN.
