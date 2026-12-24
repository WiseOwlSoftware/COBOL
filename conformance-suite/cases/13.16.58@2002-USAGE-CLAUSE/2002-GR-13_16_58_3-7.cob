      *>--- conformance-case
      *> id: 2002-GR-13_16_58_3-7
      *> rules: [GR-13.18.60.4-7, 2002-GR-13.16.58.3-7,
      *>    2014-GR-13.18.60.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.4 GR7: "Alphanumeric characters shall be
      *> represented in the storage of the computer as characters of
      *> uniform size equal to or less than the size of characters in
      *> the computer's national character set."
      *> WS-B is a number of usage display, explicitly; WS-C is so by
      *> default. Each of their characters takes one alphanumeric
      *> position of the group, and four alphanumeric characters take
      *> no more bytes than four national ones. The size itself is the
      *> implementor's.
      *> §2014:13.18.60.3 GR7 and §2002:13.16.58.3 GR7 are the same.
      *> Fails if WS-B is not three characters of the group, or if an
      *> alphanumeric character is larger than a national one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USAGEDSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-GRP.
           05  WS-A  PIC X(3) USAGE DISPLAY VALUE "ABC".
           05  WS-B  PIC 9(3) USAGE IS DISPLAY VALUE 123.
           05  WS-C  PIC X(2) VALUE "YZ".
       01  WS-B-E PIC ZZ9.
       01  X4 PIC X(4).
       01  N4 PIC N(4).
       PROCEDURE DIVISION.
           DISPLAY WS-A
           MOVE WS-B TO WS-B-E
           DISPLAY WS-B-E
           DISPLAY WS-C
           DISPLAY WS-GRP
           IF FUNCTION BYTE-LENGTH (X4)
                   > FUNCTION BYTE-LENGTH (N4)
               DISPLAY "LARGER THAN NATIONAL"
           ELSE
               DISPLAY "NOT LARGER THAN NATIONAL"
           END-IF
           STOP RUN.
