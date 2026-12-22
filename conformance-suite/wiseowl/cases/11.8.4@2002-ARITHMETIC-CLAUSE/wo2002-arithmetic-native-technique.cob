      *>--- conformance-case
      *> id: wo2002-arithmetic-native-technique
      *> rules: [2002-GR-11.8.4.2-1, 2014-GR-11.9.4.2-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.8.4.2 GR1: with NATIVE the techniques for arithmetic
      *> statements are the implementor's native ones (§2002:8.8.1.2).
      *> WiseOwl COBOL's native intermediate is exact
      *> (docs/conformance DOC-A.1-123), so B * 100 (33 digits) is held and
      *> B * 100 + 9 - B * 100 is 9 in the contained program. The outer
      *> program's ARITHMETIC IS STANDARD keeps 32 digits
      *> (§2002:8.8.1.3.1.1) and gives 0, which the contained program's
      *> NATIVE overrides (§2002:11.8.3 GR1). An implementor's choice, so
      *> never portable. A clause with no effect gives 0 twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6NATOUT.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9(31) VALUE 1000000000000000000000000000000.
       01 A PIC 9(8).
       01 A-E PIC Z(7)9.
       PROCEDURE DIVISION.
           COMPUTE A = B * 100 + 9 - B * 100
           MOVE A TO A-E
           DISPLAY "STANDARD " A-E
           CALL "W6NATIN"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6NATIN.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9(31) VALUE 1000000000000000000000000000000.
       01 A PIC 9(8).
       01 A-E PIC Z(7)9.
       PROCEDURE DIVISION.
           COMPUTE A = B * 100 + 9 - B * 100
           MOVE A TO A-E
           DISPLAY "NATIVE " A-E
           EXIT PROGRAM.
       END PROGRAM W6NATIN.
       END PROGRAM W6NATOUT.
