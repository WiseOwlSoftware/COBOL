      *>--- conformance-case
      *> id: 2002-GR-14_5_8-6-2
      *> rules: [2002-GR-14.5.8-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.8 GR6, boolean receivers: "If the JUSTIFIED
      *> clause is specified for the receiving item, alignment
      *> differs as specified in 13.16.30, JUSTIFIED clause." A
      *> shorter value is aligned at the rightmost boolean position
      *> with zero fill on the left (§2002:13.16.30.3 GR2): 101 in
      *> five positions is 00101. The leftmost positions of a longer
      *> one are truncated (GR1): 110011 in three is 011. Without the
      *> clause the results are 10100 and 110.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLJUST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 J5 PIC 1(5) USAGE DISPLAY JUSTIFIED RIGHT.
       01 J3 PIC 1(3) USAGE DISPLAY JUSTIFIED RIGHT.
       01 X5 PIC X(5).
       01 X3 PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE B"101" TO J5
           MOVE J5 TO X5
           DISPLAY "FILLED " X5
           MOVE B"110011" TO J3
           MOVE J3 TO X3
           DISPLAY "TRUNCATED " X3
           STOP RUN.
