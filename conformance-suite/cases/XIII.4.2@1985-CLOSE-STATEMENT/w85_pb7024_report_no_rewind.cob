      *>--- conformance-case
      *> id: w85_pb7024_report_no_rewind
      *> rules: [1985-GR-XIII.4.2.4-2, 1985-GR-XIII.4.5.4-8]
      *> accept: [85, 2002, 2014]
      *> requires: [A.3-33, A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024. Each line below holds in every report file
      *> category of §1985:XIII.4.2.4 GR2 (non-reel/unit, sequential
      *> single-reel/unit, sequential multi-reel/unit), whichever one
      *> the implementor's storage medium puts PRT in:
      *>  - Table 1 (§1985:XIII.4.2.4 GR3) gives the plain CLOSE the
      *>    action C, "Close Output Report File", in all three columns,
      *>    and 07 belongs to no plain CLOSE (§1985:VII.1.3.5 GRL2.1d),
      *>    so CLOSE-1 and CLOSE-2 are 00, and the file is closed: the
      *>    next OPEN is no "OPEN statement ... attempted for a file in
      *>    the open mode" (41).
      *>  - "The NO REWIND phrase will be ignored if it does not apply
      *>    to the storage medium on which the file resides"
      *>    (§1985:XIII.4.5.4 GR8). Where it applies, the file must be
      *>    at its beginning (GR9b), and the plain CLOSE before it
      *>    rewound the reel (action G of Table 1). So the OPEN WITH NO
      *>    REWIND succeeds on every medium: 07 on a non-reel/unit
      *>    medium (§1985:VII.1.3.5 GRL2.1d: "for an OPEN statement
      *>    with the NO REWIND phrase, the referenced file is on a non-
      *>    reel/unit medium"), 00 on a reel, so the test reads the
      *>    status class only (first digit 0), and the report is
      *>    produced and closed again (CLOSE-2 00).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85RC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "W85RC.RPT"
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  ST PIC XX VALUE "??".
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02 COLUMN 1 PIC X(2) VALUE "AA".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           DISPLAY "OPEN-1 " ST.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "CLOSE-1 " ST.
           OPEN OUTPUT PRT WITH NO REWIND.
           DISPLAY "OPEN-2 " ST (1:1).
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "CLOSE-2 " ST.
           STOP RUN.
