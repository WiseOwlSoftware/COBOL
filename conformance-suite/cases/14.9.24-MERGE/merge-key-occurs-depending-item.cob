      *>--- conformance-case
      *> id: merge-key-occurs-depending-item
      *> rules: [2014-SR-14.9.23.2-4, SR-14.9.24.3-4]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: merge-key-occurs-depending-item-control
      *> source-format: fixed
      *>---
      *> §2014:14.9.23.2 SR4 d), §2023:14.9.24.3 SR4 d): "A key data
      *> item shall not be a variable-length group, an
      *> occurs-depending-on data item, a dynamic-length elementary
      *> item, or an item subordinate to a dynamic-capacity table." T
      *> is described with OCCURS DEPENDING ON.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGODI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "mrgodi.srt".
           SELECT F1 ASSIGN TO "mrgodi1.dat".
           SELECT F2 ASSIGN TO "mrgodi2.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW
           RECORD IS VARYING IN SIZE FROM 7 TO 8 CHARACTERS.
       01  SR.
           05 SV PIC 9(6).
           05 T PIC 9 OCCURS 1 TO 2 TIMES DEPENDING ON N.
       FD  F1.
       01  R1 PIC X(8).
       FD  F2.
       01  R2 PIC X(8).
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
<<         MERGE SW ASCENDING KEY T USING F1 F2
               OUTPUT PROCEDURE IS OUT-SEC.
           DISPLAY "DONE".
           STOP RUN.
       OUT-SEC SECTION.
       OUT-PARA.
           RETURN SW AT END DISPLAY "NO RECORD".
