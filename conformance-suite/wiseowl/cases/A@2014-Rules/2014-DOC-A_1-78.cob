      *>--- conformance-case
      *> id: 2014-DOC-A_1-78
      *> rules: [2014-DOC-A.1-78]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:13.18.24.3 GR11: an item selected for formatting is restored
      *> to the same internal representation, "except for exclusions
      *> specified by the implementor". The two exclusions (A.1 item 85 of
      *> 2023, shared by 2014-DOC-A.1-78):
      *>  - the filler bit that completes the byte of F-B1 and F-B2 is no
      *>    item and has no text: set to 1 before the WRITE, it is 0 after
      *>    the READ. B"101" and B"0110" and a filler of 1 are X"AD", with a
      *>    filler of 0 X"AC";
      *>  - a negative zero (overpunched, "0}") comes back as a positive zero
      *>    ("0{").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A178.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d14a178.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
           FORMAT BIT CHARACTER DATA.
       01 F-REC.
           05 F-BITS.
              10 F-B1 PIC 1(3) USAGE BIT.
              10 F-B2 PIC 1(4) USAGE BIT.
           05 F-N PIC S99.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE HIGH-VALUE TO F-BITS(1:1).
           MOVE B"101" TO F-B1.
           MOVE B"0110" TO F-B2.
           MOVE "0}" TO F-N(1:2).
           IF F-BITS = X"AD" DISPLAY "FILLER ONE BEFORE" END-IF.
           IF F-N(1:2) = "0}" DISPLAY "NEGATIVE ZERO BEFORE" END-IF.
           WRITE F-REC.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "END" END-READ.
           IF F-BITS = X"AC" DISPLAY "FILLER ZERO AFTER"
               ELSE DISPLAY "FILLER KEPT" END-IF.
           IF F-N(1:2) = "0{" DISPLAY "POSITIVE ZERO AFTER"
               ELSE DISPLAY "NEGATIVE ZERO KEPT" END-IF.
           CLOSE F.
           STOP RUN.
