      *>--- conformance-case
      *> id: suite14_odo_formal_maximum_length
      *> rules: [GR-14.8.2.2-p4, 2014-GR-14.8.1.1-p4,
      *>    2002-GR-14.7.1.1-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.8.1.1 p4: "described as an occurs-depending group item
      *> passed by reference, the maximum length is used"
      *> The formal parameter is an occurs-depending group whose maximum
      *> length is 7, the length of the argument. The two conform,
      *> though the current length is 4 at entry, and the last
      *> occurrence is the last byte of the argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1T9S3A7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(7) VALUE "3ABCDEF".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "W1T9S3A7N" AS NESTED USING W
           DISPLAY W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1T9S3A7N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 N PIC 9.
          05 T PIC X OCCURS 1 TO 6 DEPENDING ON N.
       PROCEDURE DIVISION USING L.
       MAIN-P.
           DISPLAY L
           MOVE 6 TO N
           DISPLAY T(6)
           MOVE "Z" TO T(6)
           GOBACK.
       END PROGRAM W1T9S3A7N.
       END PROGRAM W1T9S3A7.
