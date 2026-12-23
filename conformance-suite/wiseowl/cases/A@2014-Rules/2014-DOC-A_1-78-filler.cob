      *>--- conformance-case
      *> id: 2014-DOC-A_1-78-filler
      *> rules: [2014-DOC-A.1-78]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:A.1 item 78, the exclusions from restoring "to the
      *> same internal representation" (§2014:13.18.24.3 GR11).
      *> WiseOwl COBOL documents the filler bits,
      *> docs/conformance/7/DOC-A.1-85.md (a): the bit that
      *> completes the byte of bit items is no item
      *> (§2014:8.5.1.5.3), and it is restored as zero. It is set
      *> to one before the WRITE; the bits of the two items come
      *> back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A178F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d14a178f.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
           FORMAT BIT DATA.
       01 F-REC.
           05 F-BITS.
              10 F-B1 PIC 1(3) USAGE BIT.
              10 F-B2 PIC 1(4) USAGE BIT.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE X"AD" TO F-BITS.
           IF F-BITS = X"AD" DISPLAY "FILLER ONE BEFORE" END-IF.
           WRITE F-REC.
           DISPLAY "WRITE " FS.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "END" END-READ.
           DISPLAY "READ " FS.
           IF F-BITS = X"AC" DISPLAY "FILLER ZERO AFTER" END-IF.
           IF F-B1 = B"101" DISPLAY "FIRST ITEM SAME" END-IF.
           IF F-B2 = B"0110" DISPLAY "SECOND ITEM SAME" END-IF.
           CLOSE F.
           STOP RUN.
