      *>--- conformance-case
      *> id: 2014-GR-10_6_3-1
      *> rules: [2014-GR-10.6.3-1]
      *> accept: [2014]
      *> files: [2014-GR-10_6_3-1-proto.cbl]
      *> build: ["2014-GR-10_6_3-1-proto.cbl > G1663LIB", "{self}"]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:10.6.3 GR1: a program prototype and a function prototype
      *> publish information in the external repository (§2014:8.13).
      *> The build step compiles the two prototypes alone; the program
      *> below has only REPOSITORY specifiers for them and binds a CALL
      *> and a function reference from that information. Without the
      *> build step both references are refused (COBOL5962).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G1663M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM G1663P
           FUNCTION G1663F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4) VALUE 7.
       01 SW PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           IF SW = 1
               CALL G1663P USING W
               MOVE FUNCTION G1663F(W) TO W
           END-IF
           DISPLAY "BOUND FROM THE REPOSITORY"
           STOP RUN.
       END PROGRAM G1663M.
