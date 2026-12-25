*>--- conformance-case
*> id: constant-length-second-subscript-data-name
*> rules: [SR-13.10.3-3, 2014-SR-13.10.2-3]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: constant-length-second-subscript-data-name-ok
*> source-format: free
*>---
*> §2023:13.10.3 SR3 (§2014:13.10.2 SR3): "All subscripts of data-name-1 and data-name-2 shall be literals." The first
*> subscript is a literal and the second is the data-name I.
*> Fails if only the first subscript is looked at.
IDENTIFICATION DIVISION.
PROGRAM-ID. P31CS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 I PIC 9 VALUE 2.
01 T.
   05 G OCCURS 2.
      10 H PIC X(4) OCCURS 2.
01 K CONSTANT AS LENGTH OF H (1, I). *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK"
    STOP RUN.
