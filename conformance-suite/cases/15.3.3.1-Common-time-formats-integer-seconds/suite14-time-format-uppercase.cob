      *>--- conformance-case
      *> id: suite14-time-format-uppercase
      *> rules: [2014-GR-15.3.1.2.1.1-p1, GR-15.3.3.1-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.3.1.2.1.1 p1: "two lowercase 'h' characters
      *> representing the hours subfield"
      *> The format writes the three subfields in uppercase. A compiler
      *> that accepts the program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W63NACP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-TIME("HHMMSS" 3600)
               TO T
           STOP RUN.
