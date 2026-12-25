      *>--- conformance-case
      *> id: accept_second_transfer_longer_than_the_portion
      *> rules: [GR-14.9.1.4-4, 2014-GR-14.9.1.3-4,
      *>    2002-GR-14.8.1.3-4, 1985-GR-VI.6.5.4-4]
      *> accept: {from: 85}
      *> stdin: accept_second_transfer_longer_than_the_portion.in
      *> source-format: fixed
      *>---
      *> §2023:14.9.1.4 GR4 (§2014:14.9.1.3 GR4, §2002:14.8.1.3 GR4,
      *> §1985:VI.6.5.4 GR4). The size of a transfer is 80 characters
      *> (docs/conformance/7/DOC-A.1-5.md). X100 takes the first line,
      *> 80 times A, and "additional data is requested" (a). The second
      *> line, 20 times B and CCCCC, is longer than the portion that
      *> remains: "only the leftmost characters of the transferred data
      *> are stored" in the portion remaining, and the rest is ignored
      *> (b). So X5 begins with the third line.
      *> Fails if the second transfer leaves its rest to the next
      *> ACCEPT, or if one of its other characters is stored.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACC2NDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 X100 PIC X(100) VALUE ALL ".".
          05 AF   PIC X(3) VALUE "XYZ".
       01 X5   PIC X(5) VALUE ".....".
       PROCEDURE DIVISION.
       MAIN-P.
           ACCEPT X100
           DISPLAY "1[" X100 "]"
           DISPLAY "2[" AF "]"
           ACCEPT X5
           DISPLAY "3[" X5 "]"
           STOP RUN.
